-- ============================================================
-- SparePart Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_SparePart_GetAll - Retrieves all SparePart records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_GetAll]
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
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), PartId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), PartId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_SparePart_GetById - Retrieves a single SparePart by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_GetById]
    @PartId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[SpareParts]
    WHERE PartId = @PartId;
END
GO

-- ============================================================
-- sp_SparePart_Insert - Creates a new SparePart record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewPartId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[SpareParts] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewPartId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SpareParts', @NewPartId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New SparePart record created');
        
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
-- sp_SparePart_Update - Updates an existing SparePart record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_Update]
    @PartId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SpareParts] WHERE PartId = @PartId)
        BEGIN
            RAISERROR('SparePart record with ID %d not found.', 16, 1, @PartId);
            RETURN;
        END
        
        UPDATE [dbo].[SpareParts]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE PartId = @PartId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SpareParts', @PartId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'SparePart record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SparePart_Delete - Soft-deletes a SparePart record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_Delete]
    @PartId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[SpareParts] WHERE PartId = @PartId)
        BEGIN
            RAISERROR('SparePart record with ID %d not found.', 16, 1, @PartId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[SpareParts]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE PartId = @PartId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('SpareParts', @PartId, 'DELETE', @DeletedByUserId, GETDATE(),
                'SparePart record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_SparePart_Search - Searches SparePart records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(PartId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SparePart_GetCount - Returns count of SparePart records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_GetCount]
    @PlantId INT = NULL,
    @Status NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- =============================================
    -- OLD IMPLEMENTATION (kept for reference - do not uncomment)
    -- Was the original logic before we added the PlantId filter
    -- Developer: Mike T. | Date: 2017-03-15
    -- =============================================
    -- SELECT *
    -- FROM [dbo].[MaintenanceOrders]
    -- WHERE Status = 'Open'
    -- AND Priority IN ('High', 'Critical')
    -- AND DueDate < GETDATE()
    -- ORDER BY DueDate ASC;
    -- 
    -- NOTE: This was too slow with full table scan.
    -- Replaced with indexed query below. Leave for reference.
    -- =============================================

    
    SELECT 
        COUNT(*) AS TotalCount,
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END) AS ActiveCount,
        SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) AS InactiveCount,
        SUM(CASE WHEN Status = 'Pending' THEN 1 ELSE 0 END) AS PendingCount,
        SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_SparePart_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[SpareParts]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_SparePart_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_SparePart_GetSummary]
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
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[SpareParts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'SparePart CRUD stored procedures created (8 SPs).'
GO
