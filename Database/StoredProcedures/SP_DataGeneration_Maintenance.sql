-- ============================================================
-- Data Generation and Maintenance Stored Procedures
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO


-- ============================================================
-- sp_DataGen_PopulateTestData
-- Generates comprehensive test data for all modules
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_DataGen_PopulateTestData]
    @PlantCount INT = 5,
    @EquipmentPerPlant INT = 20,
    @EmployeesPerPlant INT = 50,
    @MonthsOfHistory INT = 12,
    @Verbose BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @StartDate DATETIME = DATEADD(MONTH, -@MonthsOfHistory, GETDATE());
    DECLARE @i INT, @j INT, @k INT;
    DECLARE @PlantId INT, @EquipmentId INT, @EmployeeId INT;
    DECLARE @DepartmentId INT, @WarehouseId INT;
    
    IF @Verbose = 1 PRINT 'Starting test data generation...';
    IF @Verbose = 1 PRINT 'Parameters: Plants=' + CAST(@PlantCount AS VARCHAR) + ', Equipment/Plant=' + CAST(@EquipmentPerPlant AS VARCHAR) + ', Employees/Plant=' + CAST(@EmployeesPerPlant AS VARCHAR);
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- ============================================================
        -- Generate Plants
        -- ============================================================
        IF @Verbose = 1 PRINT 'Generating ' + CAST(@PlantCount AS VARCHAR) + ' plants...';
        
        SET @i = 1;
        WHILE @i <= @PlantCount
        BEGIN
            INSERT INTO Plants (Name, Location, Status, Capacity, FuelType, CommissionDate, CreatedDate)
            VALUES (
                'Power Plant ' + CAST(@i AS VARCHAR) + ' - ' + 
                    CASE @i % 5 
                        WHEN 0 THEN 'Solar Farm'
                        WHEN 1 THEN 'Gas Turbine'
                        WHEN 2 THEN 'Combined Cycle'
                        WHEN 3 THEN 'Steam Plant'
                        WHEN 4 THEN 'Wind Farm'
                    END,
                'Location ' + CAST(@i AS VARCHAR) + ', State ' + CHAR(64 + (@i % 26) + 1),
                CASE WHEN @i % 10 = 0 THEN 'Maintenance' WHEN @i % 7 = 0 THEN 'Offline' ELSE 'Online' END,
                CAST(100 + (@i * 50) AS DECIMAL(10,2)),
                CASE @i % 4 WHEN 0 THEN 'Natural Gas' WHEN 1 THEN 'Coal' WHEN 2 THEN 'Solar' ELSE 'Wind' END,
                DATEADD(YEAR, -(@i * 3), GETDATE()),
                GETDATE()
            );
            SET @i = @i + 1;
        END
        
        IF @Verbose = 1 PRINT 'Plants generated.';
        
        -- ============================================================
        -- Generate Equipment for each Plant
        -- ============================================================
        IF @Verbose = 1 PRINT 'Generating equipment...';
        
        DECLARE plant_cursor CURSOR FOR SELECT PlantId FROM Plants;
        OPEN plant_cursor;
        FETCH NEXT FROM plant_cursor INTO @PlantId;
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @j = 1;
            WHILE @j <= @EquipmentPerPlant
            BEGIN
                INSERT INTO Equipment (Name, Type, SerialNumber, Status, Capacity, PlantId, InstalledDate, LastMaintenanceDate, CreatedDate)
                VALUES (
                    CASE @j % 10
                        WHEN 0 THEN 'Gas Turbine'
                        WHEN 1 THEN 'Steam Turbine'
                        WHEN 2 THEN 'Generator'
                        WHEN 3 THEN 'Boiler'
                        WHEN 4 THEN 'Condenser'
                        WHEN 5 THEN 'Transformer'
                        WHEN 6 THEN 'Pump'
                        WHEN 7 THEN 'Compressor'
                        WHEN 8 THEN 'Heat Exchanger'
                        WHEN 9 THEN 'Fan/Blower'
                    END + ' Unit ' + CAST(@j AS VARCHAR),
                    CASE @j % 5
                        WHEN 0 THEN 'Rotating'
                        WHEN 1 THEN 'Static'
                        WHEN 2 THEN 'Electrical'
                        WHEN 3 THEN 'Piping'
                        WHEN 4 THEN 'Instrumentation'
                    END,
                    'SN-' + RIGHT('00000' + CAST(@PlantId * 1000 + @j AS VARCHAR), 6),
                    CASE 
                        WHEN @j % 12 = 0 THEN 'Critical'
                        WHEN @j % 8 = 0 THEN 'Warning'
                        WHEN @j % 5 = 0 THEN 'Stopped'
                        ELSE 'Running'
                    END,
                    CAST(10 + (@j * 5) AS DECIMAL(10,2)),
                    @PlantId,
                    DATEADD(YEAR, -ABS(CHECKSUM(NEWID()) % 15), GETDATE()),
                    DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 90), GETDATE()),
                    GETDATE()
                );
                SET @j = @j + 1;
            END
            
            FETCH NEXT FROM plant_cursor INTO @PlantId;
        END
        
        CLOSE plant_cursor;
        DEALLOCATE plant_cursor;
        
        IF @Verbose = 1 PRINT 'Equipment generated.';
        
        -- ============================================================
        -- Generate Maintenance Orders
        -- ============================================================
        IF @Verbose = 1 PRINT 'Generating maintenance orders...';
        
        DECLARE equip_cursor CURSOR FOR SELECT EquipmentId FROM Equipment;
        OPEN equip_cursor;
        FETCH NEXT FROM equip_cursor INTO @EquipmentId;
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Generate 2-5 maintenance orders per equipment
            SET @k = 1;
            DECLARE @OrderCount INT = 2 + ABS(CHECKSUM(NEWID()) % 4);
            
            WHILE @k <= @OrderCount
            BEGIN
                INSERT INTO MaintenanceOrders (Description, Priority, Status, EquipmentId, DueDate, CreatedDate)
                VALUES (
                    CASE ABS(CHECKSUM(NEWID())) % 10
                        WHEN 0 THEN 'Routine inspection and lubrication'
                        WHEN 1 THEN 'Vibration analysis and alignment check'
                        WHEN 2 THEN 'Replace worn components'
                        WHEN 3 THEN 'Calibration of instruments'
                        WHEN 4 THEN 'Clean and inspect internals'
                        WHEN 5 THEN 'Repair leak detected during rounds'
                        WHEN 6 THEN 'Overhaul and refurbishment'
                        WHEN 7 THEN 'Testing and commissioning'
                        WHEN 8 THEN 'Predictive maintenance - thermal scan'
                        WHEN 9 THEN 'Emergency repair - breakdown'
                    END,
                    CASE ABS(CHECKSUM(NEWID())) % 4
                        WHEN 0 THEN 'Low'
                        WHEN 1 THEN 'Medium'
                        WHEN 2 THEN 'High'
                        WHEN 3 THEN 'Critical'
                    END,
                    CASE ABS(CHECKSUM(NEWID())) % 5
                        WHEN 0 THEN 'Open'
                        WHEN 1 THEN 'InProgress'
                        WHEN 2 THEN 'Completed'
                        WHEN 3 THEN 'On Hold'
                        WHEN 4 THEN 'Cancelled'
                    END,
                    @EquipmentId,
                    DATEADD(DAY, ABS(CHECKSUM(NEWID()) % 60) - 30, GETDATE()),
                    DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % @MonthsOfHistory * 30), GETDATE())
                );
                SET @k = @k + 1;
            END
            
            FETCH NEXT FROM equip_cursor INTO @EquipmentId;
        END
        
        CLOSE equip_cursor;
        DEALLOCATE equip_cursor;
        
        IF @Verbose = 1 PRINT 'Maintenance orders generated.';
        
        -- ============================================================
        -- Generate Generation Logs (daily entries)
        -- ============================================================
        IF @Verbose = 1 PRINT 'Generating generation logs...';
        
        SET @i = 0;
        WHILE @i < @MonthsOfHistory * 30
        BEGIN
            DECLARE @LogDate DATE = DATEADD(DAY, -@i, GETDATE());
            
            -- One entry per plant per day
            INSERT INTO GenerationLogs (PlantId, OutputMW, LogDate, CreatedDate)
            SELECT 
                PlantId,
                CAST(Capacity * (0.5 + (ABS(CHECKSUM(NEWID()) % 40) / 100.0)) AS DECIMAL(10,2)),
                @LogDate,
                @LogDate
            FROM Plants
            WHERE Status = 'Online';
            
            SET @i = @i + 1;
        END
        
        IF @Verbose = 1 PRINT 'Generation logs generated.';
        
        -- ============================================================
        -- Generate Emissions Records
        -- ============================================================
        IF @Verbose = 1 PRINT 'Generating emissions records...';
        
        SET @i = 0;
        WHILE @i < @MonthsOfHistory * 30
        BEGIN
            SET @LogDate = DATEADD(DAY, -@i, GETDATE());
            
            INSERT INTO EmissionsRecords (PlantId, RecordDate, CO2Emissions, NOxEmissions, SO2Emissions, 
                ParticulateEmissions, ComplianceStatus, CreatedDate)
            SELECT
                PlantId,
                @LogDate,
                CAST(Capacity * 0.4 + ABS(CHECKSUM(NEWID()) % 50) AS DECIMAL(10,2)),
                CAST(ABS(CHECKSUM(NEWID()) % 200) + 50 AS DECIMAL(10,2)),
                CAST(ABS(CHECKSUM(NEWID()) % 100) + 20 AS DECIMAL(10,2)),
                CAST(ABS(CHECKSUM(NEWID()) % 30) + 5 AS DECIMAL(10,2)),
                CASE WHEN ABS(CHECKSUM(NEWID())) % 20 = 0 THEN 'Warning'
                     WHEN ABS(CHECKSUM(NEWID())) % 50 = 0 THEN 'Violation'
                     ELSE 'Compliant' END,
                @LogDate
            FROM Plants
            WHERE Status = 'Online';
            
            SET @i = @i + 7; -- Weekly emissions records
        END
        
        IF @Verbose = 1 PRINT 'Emissions records generated.';
        
        COMMIT TRANSACTION;
        
        -- Print summary
        IF @Verbose = 1
        BEGIN
            PRINT '============================================';
            PRINT 'Test data generation complete!';
            PRINT '============================================';
            PRINT 'Plants created: ' + CAST((SELECT COUNT(*) FROM Plants) AS VARCHAR);
            PRINT 'Equipment created: ' + CAST((SELECT COUNT(*) FROM Equipment) AS VARCHAR);
            PRINT 'Maintenance Orders: ' + CAST((SELECT COUNT(*) FROM MaintenanceOrders) AS VARCHAR);
            PRINT 'Generation Logs: ' + CAST((SELECT COUNT(*) FROM GenerationLogs) AS VARCHAR);
            PRINT 'Emissions Records: ' + CAST((SELECT COUNT(*) FROM EmissionsRecords) AS VARCHAR);
            PRINT '============================================';
        END
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSev INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        IF @Verbose = 1
        BEGIN
            PRINT 'ERROR: ' + @ErrorMsg;
            PRINT 'Severity: ' + CAST(@ErrorSev AS VARCHAR);
            PRINT 'State: ' + CAST(@ErrorState AS VARCHAR);
        END
        
        RAISERROR(@ErrorMsg, @ErrorSev, @ErrorState);
    END CATCH
END
GO

-- ============================================================
-- sp_Maintenance_DatabaseHealthCheck
-- Performs comprehensive database health check
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_DatabaseHealthCheck]
    @IncludeTableStats BIT = 1,
    @IncludeIndexStats BIT = 1,
    @IncludeSpaceUsage BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT '============================================';
    PRINT 'PowerPlantOps Database Health Check';
    PRINT 'Run Date: ' + CONVERT(VARCHAR(30), GETDATE(), 120);
    PRINT '============================================';
    
    -- Table row counts
    IF @IncludeTableStats = 1
    BEGIN
        SELECT 
            t.NAME AS TableName,
            p.rows AS RowCount,
            SUM(a.total_pages) * 8 AS TotalSpaceKB,
            SUM(a.used_pages) * 8 AS UsedSpaceKB,
            (SUM(a.total_pages) - SUM(a.used_pages)) * 8 AS UnusedSpaceKB
        FROM sys.tables t
        INNER JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
        INNER JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
        INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
        WHERE t.NAME NOT LIKE 'dt%' AND t.is_ms_shipped = 0 AND i.OBJECT_ID > 255
        GROUP BY t.Name, p.Rows
        ORDER BY TotalSpaceKB DESC;
    END
    
    -- Index fragmentation
    IF @IncludeIndexStats = 1
    BEGIN
        SELECT 
            OBJECT_NAME(ips.object_id) AS TableName,
            i.name AS IndexName,
            ips.index_type_desc AS IndexType,
            ips.avg_fragmentation_in_percent AS FragmentationPct,
            ips.page_count AS PageCount,
            CASE 
                WHEN ips.avg_fragmentation_in_percent > 30 THEN 'REBUILD'
                WHEN ips.avg_fragmentation_in_percent > 10 THEN 'REORGANIZE'
                ELSE 'OK'
            END AS RecommendedAction
        FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
        INNER JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
        WHERE ips.avg_fragmentation_in_percent > 5
        ORDER BY ips.avg_fragmentation_in_percent DESC;
    END
    
    -- Database size
    IF @IncludeSpaceUsage = 1
    BEGIN
        SELECT 
            DB_NAME() AS DatabaseName,
            SUM(CAST(FILEPROPERTY(name, 'SpaceUsed') AS INT)/128.0) AS UsedSpaceMB,
            SUM(size/128.0) AS TotalSizeMB,
            SUM(size/128.0) - SUM(CAST(FILEPROPERTY(name, 'SpaceUsed') AS INT)/128.0) AS FreeSpaceMB
        FROM sys.database_files;
    END
    
    PRINT '============================================';
    PRINT 'Health check complete.';
    PRINT '============================================';
END
GO

PRINT 'Data generation and maintenance procedures created.'
GO
