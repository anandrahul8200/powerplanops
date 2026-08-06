-- ============================================================
-- LeaveRequest Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_LeaveRequest_GetAll - Retrieves all LeaveRequest records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_GetAll]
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
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), RequestId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), RequestId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_LeaveRequest_GetById - Retrieves a single LeaveRequest by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_GetById]
    @RequestId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[LeaveRequests]
    WHERE RequestId = @RequestId;
END
GO

-- ============================================================
-- sp_LeaveRequest_Insert - Creates a new LeaveRequest record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewRequestId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[LeaveRequests] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewRequestId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('LeaveRequests', @NewRequestId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New LeaveRequest record created');
        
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
-- sp_LeaveRequest_Update - Updates an existing LeaveRequest record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_Update]
    @RequestId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[LeaveRequests] WHERE RequestId = @RequestId)
        BEGIN
            RAISERROR('LeaveRequest record with ID %d not found.', 16, 1, @RequestId);
            RETURN;
        END
        
        UPDATE [dbo].[LeaveRequests]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE RequestId = @RequestId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('LeaveRequests', @RequestId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'LeaveRequest record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_LeaveRequest_Delete - Soft-deletes a LeaveRequest record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_Delete]
    @RequestId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[LeaveRequests] WHERE RequestId = @RequestId)
        BEGIN
            RAISERROR('LeaveRequest record with ID %d not found.', 16, 1, @RequestId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[LeaveRequests]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE RequestId = @RequestId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('LeaveRequests', @RequestId, 'DELETE', @DeletedByUserId, GETDATE(),
                'LeaveRequest record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_LeaveRequest_Search - Searches LeaveRequest records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(RequestId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_LeaveRequest_GetCount - Returns count of LeaveRequest records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_GetCount]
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
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_LeaveRequest_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_GetByDateRange]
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
    FROM [dbo].[LeaveRequests]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_LeaveRequest_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_LeaveRequest_GetSummary]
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
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[LeaveRequests]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'LeaveRequest CRUD stored procedures created (8 SPs).'
GO
