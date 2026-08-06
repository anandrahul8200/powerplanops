-- ============================================================
-- DEAD/UNUSED STORED PROCEDURES
-- 
-- These SPs are no longer called by any application code.
-- They reference tables/columns that may no longer exist.
-- Identified during code review but never removed
-- (DBA says "what if we need them someday?")
-- 
-- Discovery tool should flag these as candidates for removal.
-- ============================================================
SET ANSI_NULLS ON
GO

-- DEAD SP: Old daily report that emailed a CSV
-- Was called by SQL Agent Job "Daily_Report_Email" which was disabled in 2018
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_DailyReportEmail]
    @RecipientList NVARCHAR(500) = 'ops-team@company.com'
AS
BEGIN
    -- This SP uses sp_send_dbmail which is disabled on the current server
    -- Even if you enabled it, the email addresses are invalid
    SET NOCOUNT ON;
    
    DECLARE @html NVARCHAR(MAX);
    SET @html = '<html><body><h2>Daily Operations Report</h2>';
    SET @html = @html + '<p>Generated: ' + CONVERT(VARCHAR(20), GETDATE(), 120) + '</p>';
    SET @html = @html + '<h3>Plant Status</h3>';
    SET @html = @html + '<table border="1"><tr><th>Plant</th><th>Status</th><th>Output</th></tr>';
    
    -- Build HTML table (the old way)
    DECLARE @plantName NVARCHAR(100), @status NVARCHAR(50);
    DECLARE plant_cur CURSOR FOR SELECT Name, Status FROM Plants;
    OPEN plant_cur;
    FETCH NEXT FROM plant_cur INTO @plantName, @status;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @html = @html + '<tr><td>' + @plantName + '</td><td>' + @status + '</td><td>-</td></tr>';
        FETCH NEXT FROM plant_cur INTO @plantName, @status;
    END
    CLOSE plant_cur;
    DEALLOCATE plant_cur;
    
    SET @html = @html + '</table></body></html>';
    
    -- This will fail - Database Mail not configured
    -- EXEC msdb.dbo.sp_send_dbmail
    --     @profile_name = 'PowerPlantOps_Mail',
    --     @recipients = @RecipientList,
    --     @subject = 'Daily Operations Report',
    --     @body = @html,
    --     @body_format = 'HTML';
    
    PRINT 'sp_OLD_DailyReportEmail is DEAD CODE - Database Mail disabled';
END
GO

-- DEAD SP: Old import from Excel spreadsheet 
-- Was used when operators filled Excel sheets and uploaded them
-- Now they enter data directly in the web app
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_ImportFromExcel]
    @FilePath NVARCHAR(500),
    @SheetName NVARCHAR(100) = 'Sheet1'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- This used OPENROWSET which requires Ad Hoc Distributed Queries enabled
    -- That feature was disabled by the DBA for security in 2019
    -- Even if enabled, the file path is on a server that no longer exists
    
    -- DECLARE @sql NVARCHAR(4000);
    -- SET @sql = 'INSERT INTO TempImport
    --             SELECT * FROM OPENROWSET(''Microsoft.ACE.OLEDB.12.0'',
    --             ''Excel 12.0;Database=' + @FilePath + ';HDR=YES'',
    --             ''SELECT * FROM [' + @SheetName + '$]'')';
    -- EXEC sp_executesql @sql;
    
    RAISERROR('Excel import is no longer supported. Use web form data entry.', 16, 1);
END
GO

-- DEAD SP: Old data sync with corporate Oracle database
-- Oracle link was removed in 2020 infrastructure migration
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_SyncFromOracle]
    @SyncType NVARCHAR(50) = 'FULL'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Linked server ORACLE_CORP was removed
    -- This SP was called nightly by SQL Agent job "Oracle_Sync_Nightly"
    -- Job was disabled in 2020
    
    -- IF @SyncType = 'FULL'
    -- BEGIN
    --     TRUNCATE TABLE EmployeeSync_Staging;
    --     INSERT INTO EmployeeSync_Staging
    --     SELECT * FROM ORACLE_CORP..HR.EMPLOYEES;
    --     
    --     MERGE INTO Employees AS target
    --     USING EmployeeSync_Staging AS source
    --     ON target.EmployeeNumber = source.EMPLOYEE_ID
    --     WHEN MATCHED THEN UPDATE SET ...
    --     WHEN NOT MATCHED THEN INSERT ...;
    -- END
    
    RAISERROR('Oracle sync removed. HR data now managed directly in PowerPlantOps.', 16, 1);
END
GO

-- DEAD SP: Old report that references a column that was dropped
-- Will error if executed because Equipment.CriticalityScore was removed
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_CriticalityMatrix]
AS
BEGIN
    SET NOCOUNT ON;
    
    -- This will fail because CriticalityScore column was dropped from Equipment table in 2021
    -- but this SP was never updated/removed
    SELECT 
        e.Name,
        e.Status,
        -- e.CriticalityScore,  -- COLUMN NO LONGER EXISTS
        e.PlantId,
        p.Name as PlantName
    FROM Equipment e
    INNER JOIN Plants p ON e.PlantId = p.PlantId
    -- WHERE e.CriticalityScore >= 8  -- Would error
    ORDER BY e.Name;
END
GO

-- DEAD SP: Referencing a table that was renamed
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_GetStaffOnShift]
    @ShiftDate DATE = NULL,
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ShiftDate IS NULL SET @ShiftDate = GETDATE();
    
    -- Table was renamed from "StaffShifts" to "EmployeeShifts" in 2020
    -- This SP still references the old name
    -- SELECT * FROM StaffShifts  -- TABLE DOESN'T EXIST
    -- WHERE ShiftDate = @ShiftDate AND (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- Quick fix added by someone but never properly tested:
    SELECT * FROM EmployeeShifts
    WHERE ShiftDate = @ShiftDate AND (@PlantId IS NULL OR PlantId = @PlantId);
END
GO

-- DEAD SP: Performance monitoring that nobody looks at
-- Writes to a PerformanceLog table that fills up and gets truncated monthly
CREATE OR ALTER PROCEDURE [dbo].[sp_OLD_LogPerformanceMetrics]
AS
BEGIN
    SET NOCOUNT ON;
    
    -- This runs every 5 minutes via SQL Agent but nobody reads the output
    -- The PerformanceLog table is 45GB and growing
    -- DBA truncates it monthly "because it's too big" defeating the purpose
    
    -- INSERT INTO PerformanceLog (MetricName, MetricValue, CapturedAt)
    -- SELECT 'CPU_Usage', ...
    -- UNION ALL SELECT 'Memory_Usage', ...
    -- UNION ALL SELECT 'Disk_IO', ...
    -- UNION ALL SELECT 'Active_Connections', ...
    
    PRINT 'Performance logging SP - runs but output is never reviewed';
END
GO

PRINT 'Dead/unused stored procedures preserved for discovery assessment.'
GO
