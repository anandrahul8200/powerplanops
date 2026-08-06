-- ============================================================
-- SafetyInspection Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_SafetyInspection_GetAll - Retrieves all SafetyInspection records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_GetAll]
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
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), InspectionId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), InspectionId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_SafetyInspection_GetById - Retrieves a single SafetyInspection by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_GetById]
    @InspectionId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[SafetyInspections]
    WHERE InspectionId = @InspectionId;
END
GO

-- ============================================================
-- sp_SafetyInspection_Insert - Creates a new SafetyInspection record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewInspectionId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[SafetyInspections] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewInspectionId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyInspections', @NewInspectionId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New SafetyInspection record created');
        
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
-- sp_SafetyInspection_Update - Updates an existing SafetyInspection record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_Update]
    @InspectionId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SafetyInspections] WHERE InspectionId = @InspectionId)
        BEGIN
            RAISERROR('SafetyInspection record with ID %d not found.', 16, 1, @InspectionId);
            RETURN;
        END
        
        UPDATE [dbo].[SafetyInspections]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE InspectionId = @InspectionId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyInspections', @InspectionId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'SafetyInspection record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SafetyInspection_Delete - Soft-deletes a SafetyInspection record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_Delete]
    @InspectionId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SafetyInspections] WHERE InspectionId = @InspectionId)
        BEGIN
            RAISERROR('SafetyInspection record with ID %d not found.', 16, 1, @InspectionId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[SafetyInspections]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE InspectionId = @InspectionId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyInspections', @InspectionId, 'DELETE', @DeletedByUserId, GETDATE(),
                'SafetyInspection record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SafetyInspection_Search - Searches SafetyInspection records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(InspectionId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SafetyInspection_GetCount - Returns count of SafetyInspection records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_GetCount]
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
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_SafetyInspection_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- =============================================
    -- TODO: Re-enable after fixing the timeout issue (JIRA-5621)
    -- This aggregation query times out on large datasets (>1M rows)
    -- Workaround: using pre-aggregated summary table instead
    -- Original developer left the company - nobody understands this query
    -- =============================================
    -- SELECT 
    --     PlantId,
    --     DATEPART(YEAR, LogDate) AS Year,
    --     DATEPART(MONTH, LogDate) AS Month,
    --     SUM(OutputMW) AS TotalOutput,
    --     AVG(OutputMW) AS AvgOutput,
    --     COUNT(*) AS RecordCount,
    --     STDEV(OutputMW) AS OutputStdDev,
    --     SUM(CASE WHEN OutputMW > Capacity * 0.9 THEN 1 ELSE 0 END) AS PeakDays,
    --     SUM(CASE WHEN OutputMW < Capacity * 0.3 THEN 1 ELSE 0 END) AS LowDays
    -- FROM GenerationLogs g
    -- INNER JOIN Plants p ON g.PlantId = p.PlantId
    -- GROUP BY PlantId, DATEPART(YEAR, LogDate), DATEPART(MONTH, LogDate)
    -- HAVING COUNT(*) > 20
    -- ORDER BY Year DESC, Month DESC;
    -- =============================================

    
    SELECT *
    FROM [dbo].[SafetyInspections]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SafetyInspection_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyInspection_GetSummary]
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
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'SafetyInspection CRUD stored procedures created (8 SPs).'
GO
