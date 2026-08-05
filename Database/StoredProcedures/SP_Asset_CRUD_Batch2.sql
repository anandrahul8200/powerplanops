-- ============================================================
-- Asset Stored Procedures (CRUD + Business Logic)
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_GetAll]
    @PlantId INT = NULL, @Status NVARCHAR(50) = NULL, @StartDate DATETIME = NULL, @EndDate DATETIME = NULL,
    @PageNumber INT = 1, @PageSize INT = 20, @SortBy NVARCHAR(50) = ''CreatedDate'', @SortDirection NVARCHAR(4) = ''DESC''
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @TotalCount INT;
    SELECT @TotalCount = COUNT(*) FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId) AND (@Status IS NULL OR Status = @Status) AND (@StartDate IS NULL OR CreatedDate >= @StartDate) AND (@EndDate IS NULL OR CreatedDate <= @EndDate);
    SELECT *, @TotalCount AS TotalRecordCount, CEILING(CAST(@TotalCount AS FLOAT) / @PageSize) AS TotalPages
    FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId) AND (@Status IS NULL OR Status = @Status) AND (@StartDate IS NULL OR CreatedDate >= @StartDate) AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    ORDER BY CASE WHEN @SortDirection = ''ASC'' THEN CASE @SortBy WHEN ''CreatedDate'' THEN CONVERT(NVARCHAR(50), CreatedDate, 120) WHEN ''Status'' THEN Status ELSE CONVERT(NVARCHAR(50), AssetId) END END ASC,
             CASE WHEN @SortDirection = ''DESC'' THEN CASE @SortBy WHEN ''CreatedDate'' THEN CONVERT(NVARCHAR(50), CreatedDate, 120) WHEN ''Status'' THEN Status ELSE CONVERT(NVARCHAR(50), AssetId) END END DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_GetById] @AssetId INT
AS BEGIN SET NOCOUNT ON; SELECT * FROM [dbo].[Assets] WHERE AssetId = @AssetId; END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_Insert] @Status NVARCHAR(50), @PlantId INT, @CreatedByUserId INT, @Notes NVARCHAR(2000) = NULL, @NewAssetId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY BEGIN TRANSACTION;
    INSERT INTO [dbo].[Assets] (Status, PlantId, CreatedDate) VALUES (@Status, @PlantId, GETDATE());
    SET @NewAssetId = SCOPE_IDENTITY();
    INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details) VALUES (''Assets'', @NewAssetId, ''INSERT'', @CreatedByUserId, GETDATE(), ''New Asset record created'');
    COMMIT TRANSACTION;
    END TRY BEGIN CATCH IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION; THROW; END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_Update] @AssetId INT, @Status NVARCHAR(50), @Notes NVARCHAR(2000) = NULL, @ModifiedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Assets] WHERE AssetId = @AssetId) BEGIN RAISERROR(''Asset record not found.'', 16, 1); RETURN; END
    UPDATE [dbo].[Assets] SET Status = @Status, ModifiedDate = GETDATE() WHERE AssetId = @AssetId;
    INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details) VALUES (''Assets'', @AssetId, ''UPDATE'', @ModifiedByUserId, GETDATE(), ''Asset updated to status: '' + @Status);
    COMMIT TRANSACTION;
    END TRY BEGIN CATCH IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION; THROW; END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_Delete] @AssetId INT, @DeletedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Assets] WHERE AssetId = @AssetId) BEGIN RAISERROR(''Asset not found.'', 16, 1); RETURN; END
    UPDATE [dbo].[Assets] SET Status = ''Deleted'', ModifiedDate = GETDATE() WHERE AssetId = @AssetId;
    INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details) VALUES (''Assets'', @AssetId, ''DELETE'', @DeletedByUserId, GETDATE(), ''Asset soft-deleted'');
    COMMIT TRANSACTION;
    END TRY BEGIN CATCH IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION; THROW; END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_Search] @SearchTerm NVARCHAR(200), @PlantId INT = NULL, @MaxResults INT = 50
AS BEGIN SET NOCOUNT ON; SELECT TOP (@MaxResults) * FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId) AND (Status LIKE ''%'' + @SearchTerm + ''%'' OR CAST(AssetId AS NVARCHAR(20)) = @SearchTerm) ORDER BY CreatedDate DESC; END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_GetCount] @PlantId INT = NULL, @Status NVARCHAR(50) = NULL
AS BEGIN SET NOCOUNT ON; SELECT COUNT(*) AS TotalCount, SUM(CASE WHEN Status = ''Active'' THEN 1 ELSE 0 END) AS ActiveCount, SUM(CASE WHEN Status = ''Pending'' THEN 1 ELSE 0 END) AS PendingCount, SUM(CASE WHEN Status = ''Completed'' THEN 1 ELSE 0 END) AS CompletedCount FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId) AND (@Status IS NULL OR Status = @Status); END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_GetByDateRange] @StartDate DATETIME, @EndDate DATETIME, @PlantId INT = NULL
AS BEGIN SET NOCOUNT ON; SELECT * FROM [dbo].[Assets] WHERE CreatedDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId) ORDER BY CreatedDate DESC; END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Asset_GetSummary] @PlantId INT = NULL, @Period NVARCHAR(20) = ''Month''
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StartDate DATETIME = CASE @Period WHEN ''Day'' THEN DATEADD(DAY,-1,GETDATE()) WHEN ''Week'' THEN DATEADD(WEEK,-1,GETDATE()) WHEN ''Month'' THEN DATEADD(MONTH,-1,GETDATE()) ELSE DATEADD(YEAR,-1,GETDATE()) END;
    SELECT COUNT(*) AS TotalRecords, SUM(CASE WHEN CreatedDate >= @StartDate THEN 1 ELSE 0 END) AS RecentRecords, MIN(CreatedDate) AS OldestRecord, MAX(CreatedDate) AS NewestRecord FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId);
    SELECT Status, COUNT(*) AS Count FROM [dbo].[Assets] WHERE (@PlantId IS NULL OR PlantId = @PlantId) AND CreatedDate >= @StartDate GROUP BY Status ORDER BY Count DESC;
END
GO

PRINT ''Asset stored procedures created (8 SPs).''
GO
