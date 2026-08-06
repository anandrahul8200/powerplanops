-- ============================================================
-- SafetyAction Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_SafetyAction_GetAll - Retrieves all SafetyAction records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_GetAll]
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
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), ActionId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), ActionId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_SafetyAction_GetById - Retrieves a single SafetyAction by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_GetById]
    @ActionId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[SafetyActions]
    WHERE ActionId = @ActionId;
END
GO

-- ============================================================
-- sp_SafetyAction_Insert - Creates a new SafetyAction record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewActionId INT OUTPUT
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

    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[SafetyActions] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewActionId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyActions', @NewActionId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New SafetyAction record created');
        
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
-- sp_SafetyAction_Update - Updates an existing SafetyAction record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_Update]
    @ActionId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SafetyActions] WHERE ActionId = @ActionId)
        BEGIN
            RAISERROR('SafetyAction record with ID %d not found.', 16, 1, @ActionId);
            RETURN;
        END
        
        UPDATE [dbo].[SafetyActions]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE ActionId = @ActionId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyActions', @ActionId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'SafetyAction record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SafetyAction_Delete - Soft-deletes a SafetyAction record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_Delete]
    @ActionId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SafetyActions] WHERE ActionId = @ActionId)
        BEGIN
            RAISERROR('SafetyAction record with ID %d not found.', 16, 1, @ActionId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[SafetyActions]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE ActionId = @ActionId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SafetyActions', @ActionId, 'DELETE', @DeletedByUserId, GETDATE(),
                'SafetyAction record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SafetyAction_Search - Searches SafetyAction records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(ActionId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SafetyAction_GetCount - Returns count of SafetyAction records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_GetCount]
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
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_SafetyAction_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[SafetyActions]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SafetyAction_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SafetyAction_GetSummary]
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
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[SafetyActions]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'SafetyAction CRUD stored procedures created (8 SPs).'
GO
