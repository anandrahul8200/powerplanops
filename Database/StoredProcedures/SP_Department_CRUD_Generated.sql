-- ============================================================
-- Department Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_Department_GetAll - Retrieves all Department records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_GetAll]
    @PlantId INT = NULL,
    @Status NVARCHAR(50) = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20,
    @SortBy NVARCHAR(50) = 'CreatedDate',
    @SortDirection NVARCHAR(4) = 'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @TotalCount INT;
    
    -- Get total count for pagination
    SELECT @TotalCount = COUNT(*)
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), DepartmentId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), DepartmentId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_Department_GetById - Retrieves a single Department by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_GetById]
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- =============================================
    -- DEAD CODE: Was for the email report that got disabled
    -- SQL Agent job "Weekly_Safety_Report" was disabled in 2021
    -- This entire block is unreachable but "might be needed again"
    -- =============================================
    -- DECLARE @ReportHtml NVARCHAR(MAX) = '<html><body>';
    -- SET @ReportHtml = @ReportHtml + '<h2>Weekly Safety Summary</h2>';
    -- SET @ReportHtml = @ReportHtml + '<table border=1>';
    -- SELECT @ReportHtml = @ReportHtml + '<tr><td>' + Title + '</td><td>' + Severity + '</td></tr>'
    -- FROM Incidents WHERE CreatedDate >= DATEADD(WEEK, -1, GETDATE());
    -- SET @ReportHtml = @ReportHtml + '</table></body></html>';
    -- 
    -- EXEC msdb.dbo.sp_send_dbmail
    --     @profile_name = 'Safety_Reports',
    --     @recipients = 'safety-team@company.com',
    --     @subject = 'Weekly Safety Summary',
    --     @body = @ReportHtml,
    --     @body_format = 'HTML';
    -- =============================================

    
    SELECT *
    FROM [dbo].[Departments]
    WHERE DepartmentId = @DepartmentId;
END
GO

-- ============================================================
-- sp_Department_Insert - Creates a new Department record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewDepartmentId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[Departments] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewDepartmentId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Departments', @NewDepartmentId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New Department record created');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

-- ============================================================
-- sp_Department_Update - Updates an existing Department record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_Update]
    @DepartmentId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[Departments] WHERE DepartmentId = @DepartmentId)
        BEGIN
            RAISERROR('Department record with ID %d not found.', 16, 1, @DepartmentId);
            RETURN;
        END
        
        UPDATE [dbo].[Departments]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE DepartmentId = @DepartmentId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Departments', @DepartmentId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'Department record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_Department_Delete - Soft-deletes a Department record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_Delete]
    @DepartmentId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[Departments] WHERE DepartmentId = @DepartmentId)
        BEGIN
            RAISERROR('Department record with ID %d not found.', 16, 1, @DepartmentId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[Departments]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE DepartmentId = @DepartmentId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Departments', @DepartmentId, 'DELETE', @DeletedByUserId, GETDATE(),
                'Department record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_Department_Search - Searches Department records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(DepartmentId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_Department_GetCount - Returns count of Department records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_GetCount]
    @PlantId INT = NULL,
    @Status NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        COUNT(*) AS TotalCount,
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END) AS ActiveCount,
        SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) AS InactiveCount,
        SUM(CASE WHEN Status = 'Pending' THEN 1 ELSE 0 END) AS PendingCount,
        SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_Department_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[Departments]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_Department_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Department_GetSummary]
    @PlantId INT = NULL,
    @Period NVARCHAR(20) = 'Month' -- Day, Week, Month, Year
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @StartDate DATETIME;
    SET @StartDate = CASE @Period
        WHEN 'Day' THEN DATEADD(DAY, -1, GETDATE())
        WHEN 'Week' THEN DATEADD(WEEK, -1, GETDATE())
        WHEN 'Month' THEN DATEADD(MONTH, -1, GETDATE())
        WHEN 'Year' THEN DATEADD(YEAR, -1, GETDATE())
        ELSE DATEADD(MONTH, -1, GETDATE())
    END;
    
    -- Summary counts
    SELECT 
        COUNT(*) AS TotalRecords,
        SUM(CASE WHEN CreatedDate >= @StartDate THEN 1 ELSE 0 END) AS RecentRecords,
        MIN(CreatedDate) AS OldestRecord,
        MAX(CreatedDate) AS NewestRecord
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[Departments]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'Department CRUD stored procedures created (8 SPs).'
GO
