-- ============================================================
-- EmployeeShift Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_EmployeeShift_GetAll - Retrieves all EmployeeShift records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_GetAll]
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
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), ShiftId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), ShiftId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_EmployeeShift_GetById - Retrieves a single EmployeeShift by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_GetById]
    @ShiftId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[EmployeeShifts]
    WHERE ShiftId = @ShiftId;
END
GO

-- ============================================================
-- sp_EmployeeShift_Insert - Creates a new EmployeeShift record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewShiftId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[EmployeeShifts] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewShiftId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('EmployeeShifts', @NewShiftId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New EmployeeShift record created');
        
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
-- sp_EmployeeShift_Update - Updates an existing EmployeeShift record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_Update]
    @ShiftId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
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

    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[EmployeeShifts] WHERE ShiftId = @ShiftId)
        BEGIN
            RAISERROR('EmployeeShift record with ID %d not found.', 16, 1, @ShiftId);
            RETURN;
        END
        
        UPDATE [dbo].[EmployeeShifts]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE ShiftId = @ShiftId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('EmployeeShifts', @ShiftId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'EmployeeShift record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_EmployeeShift_Delete - Soft-deletes a EmployeeShift record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_Delete]
    @ShiftId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[EmployeeShifts] WHERE ShiftId = @ShiftId)
        BEGIN
            RAISERROR('EmployeeShift record with ID %d not found.', 16, 1, @ShiftId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[EmployeeShifts]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE ShiftId = @ShiftId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('EmployeeShifts', @ShiftId, 'DELETE', @DeletedByUserId, GETDATE(),
                'EmployeeShift record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_EmployeeShift_Search - Searches EmployeeShift records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(ShiftId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_EmployeeShift_GetCount - Returns count of EmployeeShift records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_GetCount]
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
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_EmployeeShift_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[EmployeeShifts]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_EmployeeShift_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmployeeShift_GetSummary]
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
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[EmployeeShifts]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'EmployeeShift CRUD stored procedures created (8 SPs).'
GO
