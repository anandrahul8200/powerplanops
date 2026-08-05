-- ============================================================
-- Safety Module Stored Procedures - CRUD Operations
-- Power Plant Operations Management System
-- ============================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- SP 1: sp_Incident_GetAll
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_GetAll]
    @PlantId INT = NULL,
    @Status NVARCHAR(50) = NULL,
    @Severity NVARCHAR(50) = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20,
    @SortBy NVARCHAR(50) = 'IncidentDate',
    @SortDirection NVARCHAR(4) = 'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    SELECT 
        i.IncidentId,
        i.Title,
        i.Description,
        i.IncidentDate,
        i.Severity,
        i.Status,
        i.Location,
        i.Category,
        i.IsNearMiss,
        i.OshaReportable,
        i.LostTimeIncident,
        i.DaysLost,
        i.WitnessesCount,
        i.CreatedDate,
        i.DateClosed,
        p.Name AS PlantName,
        e.Name AS EquipmentName,
        ru.FullName AS ReportedByName,
        au.FullName AS AssignedToName,
        (SELECT COUNT(*) FROM IncidentWitnesses w WHERE w.IncidentId = i.IncidentId) AS WitnessRecordCount,
        (SELECT COUNT(*) FROM IncidentAttachments a WHERE a.IncidentId = i.IncidentId) AS AttachmentCount,
        (SELECT COUNT(*) FROM IncidentInvestigations inv WHERE inv.IncidentId = i.IncidentId) AS InvestigationCount
    FROM [dbo].[Incidents] i
    INNER JOIN [dbo].[Plants] p ON i.PlantId = p.PlantId
    LEFT JOIN [dbo].[Equipment] e ON i.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Users] ru ON i.ReportedByUserId = ru.UserId
    LEFT JOIN [dbo].[Users] au ON i.AssignedToUserId = au.UserId
    WHERE (@PlantId IS NULL OR i.PlantId = @PlantId)
      AND (@Status IS NULL OR i.Status = @Status)
      AND (@Severity IS NULL OR i.Severity = @Severity)
      AND (@StartDate IS NULL OR i.IncidentDate >= @StartDate)
      AND (@EndDate IS NULL OR i.IncidentDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortBy = 'IncidentDate' AND @SortDirection = 'ASC' THEN i.IncidentDate END ASC,
        CASE WHEN @SortBy = 'IncidentDate' AND @SortDirection = 'DESC' THEN i.IncidentDate END DESC,
        CASE WHEN @SortBy = 'Severity' AND @SortDirection = 'ASC' THEN i.Severity END ASC,
        CASE WHEN @SortBy = 'Severity' AND @SortDirection = 'DESC' THEN i.Severity END DESC,
        CASE WHEN @SortBy = 'Status' AND @SortDirection = 'ASC' THEN i.Status END ASC,
        CASE WHEN @SortBy = 'Status' AND @SortDirection = 'DESC' THEN i.Status END DESC,
        i.IncidentDate DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Return total count for pagination
    SELECT COUNT(*) AS TotalCount
    FROM [dbo].[Incidents] i
    WHERE (@PlantId IS NULL OR i.PlantId = @PlantId)
      AND (@Status IS NULL OR i.Status = @Status)
      AND (@Severity IS NULL OR i.Severity = @Severity)
      AND (@StartDate IS NULL OR i.IncidentDate >= @StartDate)
      AND (@EndDate IS NULL OR i.IncidentDate <= @EndDate);
END
GO

-- ============================================================
-- SP 2: sp_Incident_GetById
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_GetById]
    @IncidentId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        i.*,
        p.Name AS PlantName,
        p.Location AS PlantLocation,
        e.Name AS EquipmentName,
        e.SerialNumber AS EquipmentSerialNumber,
        ru.FullName AS ReportedByName,
        ru.Email AS ReportedByEmail,
        au.FullName AS AssignedToName,
        au.Email AS AssignedToEmail
    FROM [dbo].[Incidents] i
    INNER JOIN [dbo].[Plants] p ON i.PlantId = p.PlantId
    LEFT JOIN [dbo].[Equipment] e ON i.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Users] ru ON i.ReportedByUserId = ru.UserId
    LEFT JOIN [dbo].[Users] au ON i.AssignedToUserId = au.UserId
    WHERE i.IncidentId = @IncidentId;
    
    -- Return witnesses
    SELECT w.*
    FROM [dbo].[IncidentWitnesses] w
    WHERE w.IncidentId = @IncidentId
    ORDER BY w.CreatedDate;
    
    -- Return attachments
    SELECT a.*
    FROM [dbo].[IncidentAttachments] a
    WHERE a.IncidentId = @IncidentId
    ORDER BY a.UploadDate DESC;
    
    -- Return investigations
    SELECT inv.*, u.FullName AS LeadInvestigatorName
    FROM [dbo].[IncidentInvestigations] inv
    INNER JOIN [dbo].[Users] u ON inv.LeadInvestigatorId = u.UserId
    WHERE inv.IncidentId = @IncidentId
    ORDER BY inv.StartDate DESC;
    
    -- Return safety actions
    SELECT sa.*, u.FullName AS AssignedToName
    FROM [dbo].[SafetyActions] sa
    INNER JOIN [dbo].[Users] u ON sa.AssignedToUserId = u.UserId
    WHERE sa.IncidentId = @IncidentId
    ORDER BY sa.DueDate;
END
GO

-- ============================================================
-- SP 3: sp_Incident_Create
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_Create]
    @Title NVARCHAR(200),
    @Description NVARCHAR(4000),
    @IncidentDate DATETIME,
    @Severity NVARCHAR(50),
    @Location NVARCHAR(100),
    @ReportedByUserId INT,
    @PlantId INT,
    @EquipmentId INT = NULL,
    @Category NVARCHAR(100) = NULL,
    @IsNearMiss BIT = 0,
    @WeatherConditions NVARCHAR(100) = NULL,
    @NewIncidentId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[Incidents] (
            Title, Description, IncidentDate, Severity, Status, Location,
            ReportedByUserId, PlantId, EquipmentId, Category, IsNearMiss,
            WeatherConditions, CreatedDate
        )
        VALUES (
            @Title, @Description, @IncidentDate, @Severity, 'Open', @Location,
            @ReportedByUserId, @PlantId, @EquipmentId, @Category, @IsNearMiss,
            @WeatherConditions, GETDATE()
        );
        
        SET @NewIncidentId = SCOPE_IDENTITY();
        
        -- Log the creation
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Incidents', @NewIncidentId, 'CREATE', @ReportedByUserId, GETDATE(), 
                'New incident created: ' + @Title);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- SP 4: sp_Incident_Update
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_Update]
    @IncidentId INT,
    @Title NVARCHAR(200),
    @Description NVARCHAR(4000),
    @Severity NVARCHAR(50),
    @Status NVARCHAR(50),
    @Location NVARCHAR(100),
    @RootCause NVARCHAR(500) = NULL,
    @CorrectiveActions NVARCHAR(2000) = NULL,
    @PreventiveMeasures NVARCHAR(2000) = NULL,
    @AssignedToUserId INT = NULL,
    @Category NVARCHAR(100) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @OldStatus NVARCHAR(50);
        SELECT @OldStatus = Status FROM [dbo].[Incidents] WHERE IncidentId = @IncidentId;
        
        UPDATE [dbo].[Incidents]
        SET Title = @Title,
            Description = @Description,
            Severity = @Severity,
            Status = @Status,
            Location = @Location,
            RootCause = @RootCause,
            CorrectiveActions = @CorrectiveActions,
            PreventiveMeasures = @PreventiveMeasures,
            AssignedToUserId = @AssignedToUserId,
            Category = @Category,
            DateClosed = CASE WHEN @Status = 'Closed' AND @OldStatus <> 'Closed' THEN GETDATE() ELSE DateClosed END,
            ModifiedDate = GETDATE()
        WHERE IncidentId = @IncidentId;
        
        -- Log the update
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Incidents', @IncidentId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'Incident updated. Status: ' + @OldStatus + ' -> ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- SP 5: sp_Incident_Delete
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_Delete]
    @IncidentId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Delete related records first
        DELETE FROM [dbo].[InvestigationTeamMembers] WHERE InvestigationId IN 
            (SELECT InvestigationId FROM [dbo].[IncidentInvestigations] WHERE IncidentId = @IncidentId);
        DELETE FROM [dbo].[IncidentInvestigations] WHERE IncidentId = @IncidentId;
        DELETE FROM [dbo].[SafetyActions] WHERE IncidentId = @IncidentId;
        DELETE FROM [dbo].[IncidentWitnesses] WHERE IncidentId = @IncidentId;
        DELETE FROM [dbo].[IncidentAttachments] WHERE IncidentId = @IncidentId;
        DELETE FROM [dbo].[Incidents] WHERE IncidentId = @IncidentId;
        
        -- Log the deletion
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Incidents', @IncidentId, 'DELETE', @DeletedByUserId, GETDATE(), 'Incident deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- SP 6: sp_Incident_GetStatistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_GetStatistics]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    -- Overall counts
    SELECT 
        COUNT(*) AS TotalIncidents,
        SUM(CASE WHEN Status = 'Open' THEN 1 ELSE 0 END) AS OpenIncidents,
        SUM(CASE WHEN Status = 'Closed' THEN 1 ELSE 0 END) AS ClosedIncidents,
        SUM(CASE WHEN Status = 'InProgress' THEN 1 ELSE 0 END) AS InProgressIncidents,
        SUM(CASE WHEN IsNearMiss = 1 THEN 1 ELSE 0 END) AS NearMisses,
        SUM(CASE WHEN OshaReportable = 1 THEN 1 ELSE 0 END) AS OshaReportableCount,
        SUM(CASE WHEN LostTimeIncident = 1 THEN 1 ELSE 0 END) AS LostTimeCount,
        SUM(ISNULL(DaysLost, 0)) AS TotalDaysLost,
        AVG(DATEDIFF(DAY, IncidentDate, ISNULL(DateClosed, GETDATE()))) AS AvgResolutionDays
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate;
    
    -- By severity
    SELECT 
        Severity,
        COUNT(*) AS Count
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate
    GROUP BY Severity
    ORDER BY Count DESC;
    
    -- Monthly trend
    SELECT 
        YEAR(IncidentDate) AS Year,
        MONTH(IncidentDate) AS Month,
        COUNT(*) AS IncidentCount,
        SUM(CASE WHEN LostTimeIncident = 1 THEN 1 ELSE 0 END) AS LTICount
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate
    GROUP BY YEAR(IncidentDate), MONTH(IncidentDate)
    ORDER BY Year, Month;
    
    -- By category
    SELECT 
        ISNULL(Category, 'Uncategorized') AS Category,
        COUNT(*) AS Count
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate
    GROUP BY Category
    ORDER BY Count DESC;
END
GO

-- ============================================================
-- SP 7: sp_Incident_Search
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Incident_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        i.IncidentId,
        i.Title,
        i.Severity,
        i.Status,
        i.IncidentDate,
        i.Location,
        p.Name AS PlantName
    FROM [dbo].[Incidents] i
    INNER JOIN [dbo].[Plants] p ON i.PlantId = p.PlantId
    WHERE (i.Title LIKE '%' + @SearchTerm + '%'
        OR i.Description LIKE '%' + @SearchTerm + '%'
        OR i.Location LIKE '%' + @SearchTerm + '%'
        OR i.Category LIKE '%' + @SearchTerm + '%'
        OR i.RootCause LIKE '%' + @SearchTerm + '%')
      AND (@PlantId IS NULL OR i.PlantId = @PlantId)
    ORDER BY i.IncidentDate DESC;
END
GO

PRINT 'Safety CRUD stored procedures created (7 SPs).'
GO
