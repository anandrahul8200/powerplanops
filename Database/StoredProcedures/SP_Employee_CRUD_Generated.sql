-- ============================================================
-- Employee Module - CRUD Stored Procedures (Auto-Generated)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- sp_Employee_GetAll - Retrieves all Employee records with filtering
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_GetAll]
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
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    
    -- Return paginated results
    SELECT *,
           @TotalCount AS TotalRecordCount,
           CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status)
      AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
      AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY
        CASE WHEN @SortDirection = 'ASC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), EmployeeId, 120)
            END
        END ASC,
        CASE WHEN @SortDirection = 'DESC' THEN
            CASE @SortBy
                WHEN 'CreatedDate' THEN CONVERT(NVARCHAR(50), CreatedDate, 120)
                WHEN 'Status' THEN Status
                ELSE CONVERT(NVARCHAR(50), EmployeeId, 120)
            END
        END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ============================================================
-- sp_Employee_GetById - Retrieves a single Employee by ID
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_GetById]
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[Employees]
    WHERE EmployeeId = @EmployeeId;
END
GO

-- ============================================================
-- sp_Employee_Insert - Creates a new Employee record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_Insert]
    @Status NVARCHAR(50),
    @PlantId INT,
    @CreatedByUserId INT,
    @Notes NVARCHAR(2000) = NULL,
    @NewEmployeeId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        INSERT INTO [dbo].[Employees] (
            Status, PlantId, CreatedDate
        )
        VALUES (
            @Status, @PlantId, GETDATE()
        );
        
        SET @NewEmployeeId = SCOPE_IDENTITY();
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Employees', @NewEmployeeId, 'INSERT', @CreatedByUserId, GETDATE(),
                'New Employee record created');
        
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
-- sp_Employee_Update - Updates an existing Employee record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_Update]
    @EmployeeId INT,
    @Status NVARCHAR(50),
    @Notes NVARCHAR(2000) = NULL,
    @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[Employees] WHERE EmployeeId = @EmployeeId)
        BEGIN
            RAISERROR('Employee record with ID %d not found.', 16, 1, @EmployeeId);
            RETURN;
        END
        
        UPDATE [dbo].[Employees]
        SET Status = @Status,
            ModifiedDate = GETDATE()
        WHERE EmployeeId = @EmployeeId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Employees', @EmployeeId, 'UPDATE', @ModifiedByUserId, GETDATE(),
                'Employee record updated. New status: ' + @Status);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_Employee_Delete - Soft-deletes a Employee record
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_Delete]
    @EmployeeId INT,
    @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check record exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[Employees] WHERE EmployeeId = @EmployeeId)
        BEGIN
            RAISERROR('Employee record with ID %d not found.', 16, 1, @EmployeeId);
            RETURN;
        END
        
        -- Soft delete by setting status
        UPDATE [dbo].[Employees]
        SET Status = 'Deleted',
            ModifiedDate = GETDATE()
        WHERE EmployeeId = @EmployeeId;
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Employees', @EmployeeId, 'DELETE', @DeletedByUserId, GETDATE(),
                'Employee record soft-deleted');
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ============================================================
-- sp_Employee_Search - Searches Employee records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_Search]
    @SearchTerm NVARCHAR(200),
    @PlantId INT = NULL,
    @MaxResults INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@MaxResults) *
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (Status LIKE '%' + @SearchTerm + '%'
           OR CAST(EmployeeId AS NVARCHAR(20)) = @SearchTerm)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_Employee_GetCount - Returns count of Employee records
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_GetCount]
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
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND (@Status IS NULL OR Status = @Status);
END
GO

-- ============================================================
-- sp_Employee_GetByDateRange - Gets records in date range
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_GetByDateRange]
    @StartDate DATETIME,
    @EndDate DATETIME,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM [dbo].[Employees]
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR PlantId = @PlantId)
    ORDER BY CreatedDate DESC;
END
GO

-- ============================================================
-- sp_Employee_GetSummary - Returns summary statistics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Employee_GetSummary]
    @PlantId INT = NULL,
    @Period NVARCHAR(20) = 'Month' -- Day, Week, Month, Year
AS
BEGIN
    SET NOCOUNT ON;

    -- =============================================
    -- HACK: Temporary fix for duplicate records issue
    -- Added 2020-08-15 by DBA during production incident
    -- "Temporary" = still here 4 years later
    -- =============================================
    -- DELETE t FROM (
    --     SELECT *, ROW_NUMBER() OVER (PARTITION BY EmployeeId, EntryDate ORDER BY CreatedDate DESC) AS rn
    --     FROM TimeEntries
    -- ) t WHERE t.rn > 1;
    -- =============================================

    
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
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Status distribution
    SELECT Status, COUNT(*) AS Count
    FROM [dbo].[Employees]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND CreatedDate >= @StartDate
    GROUP BY Status
    ORDER BY Count DESC;
END
GO

PRINT 'Employee CRUD stored procedures created (8 SPs).'
GO
