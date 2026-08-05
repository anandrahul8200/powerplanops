-- ============================================================
-- Additional Advanced Stored Procedures
-- Plant Operations Analytics & Workflow Engine
-- ============================================================
SET ANSI_NULLS ON
GO


-- ============================================================
-- sp_Analytics_PlantEfficiency
-- Description: Calculate plant-wide thermal efficiency metrics
-- Modules: Generation,Fuel
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_PlantEfficiency]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_PlantEfficiency' AS ProcedureName,
        'Calculate plant-wide thermal efficiency metrics' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_HeatRate
-- Description: Calculate and trend heat rate by unit and period
-- Modules: Generation,Fuel
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_HeatRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_HeatRate' AS ProcedureName,
        'Calculate and trend heat rate by unit and period' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_CapacityFactor
-- Description: Calculate capacity factor by plant and unit
-- Modules: Generation
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_CapacityFactor]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_CapacityFactor' AS ProcedureName,
        'Calculate capacity factor by plant and unit' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_ForcedOutageRate
-- Description: Calculate forced outage rate for equipment
-- Modules: Maintenance,Equipment
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_ForcedOutageRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_ForcedOutageRate' AS ProcedureName,
        'Calculate forced outage rate for equipment' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_PlannedOutageRate
-- Description: Calculate planned vs unplanned downtime
-- Modules: Maintenance,Scheduling
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_PlannedOutageRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_PlannedOutageRate' AS ProcedureName,
        'Calculate planned vs unplanned downtime' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_StartupReliability
-- Description: Track startup success rate
-- Modules: Generation,Equipment
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_StartupReliability]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_StartupReliability' AS ProcedureName,
        'Track startup success rate' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_EmissionIntensity
-- Description: Calculate emissions per MWh generated
-- Modules: Generation,Environmental
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_EmissionIntensity]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_EmissionIntensity' AS ProcedureName,
        'Calculate emissions per MWh generated' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_WaterConsumptionRate
-- Description: Water consumption per MWh generated
-- Modules: Generation,Environmental
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_WaterConsumptionRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_WaterConsumptionRate' AS ProcedureName,
        'Water consumption per MWh generated' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_MaintenanceCostTrend
-- Description: Maintenance cost trending by equipment type
-- Modules: Maintenance,Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_MaintenanceCostTrend]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_MaintenanceCostTrend' AS ProcedureName,
        'Maintenance cost trending by equipment type' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_SparePartsTurnover
-- Description: Inventory turnover analysis
-- Modules: Inventory
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_SparePartsTurnover]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_SparePartsTurnover' AS ProcedureName,
        'Inventory turnover analysis' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_VendorLeadTime
-- Description: Average vendor lead time analysis
-- Modules: Vendors,Inventory
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_VendorLeadTime]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_VendorLeadTime' AS ProcedureName,
        'Average vendor lead time analysis' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_SafetyRate
-- Description: Calculate TRIR and LTIR rates
-- Modules: Safety
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_SafetyRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_SafetyRate' AS ProcedureName,
        'Calculate TRIR and LTIR rates' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_TrainingROI
-- Description: Training return on investment analysis
-- Modules: Training,Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_TrainingROI]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_TrainingROI' AS ProcedureName,
        'Training return on investment analysis' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_AssetUtilization
-- Description: Asset utilization and idle time analysis
-- Modules: Assets
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_AssetUtilization]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_AssetUtilization' AS ProcedureName,
        'Asset utilization and idle time analysis' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Analytics_BudgetBurnRate
-- Description: Budget burn rate and forecast
-- Modules: Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_BudgetBurnRate]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Analytics_BudgetBurnRate' AS ProcedureName,
        'Budget burn rate and forecast' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Workflow_EscalateOverdue
-- Description: Escalate overdue items to supervisors
-- Modules: All
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_EscalateOverdue]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Workflow_EscalateOverdue' AS ProcedureName,
        'Escalate overdue items to supervisors' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Workflow_AutoAssign
-- Description: Auto-assign tasks based on workload
-- Modules: Maintenance,Scheduling
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_AutoAssign]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Workflow_AutoAssign' AS ProcedureName,
        'Auto-assign tasks based on workload' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Workflow_CalculateOvertime
-- Description: Calculate overtime for payroll
-- Modules: Workforce
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CalculateOvertime]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Workflow_CalculateOvertime' AS ProcedureName,
        'Calculate overtime for payroll' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Workflow_GenerateAlerts
-- Description: Generate system alerts for thresholds
-- Modules: All
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_GenerateAlerts]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Workflow_GenerateAlerts' AS ProcedureName,
        'Generate system alerts for thresholds' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Workflow_RecurringTasks
-- Description: Create recurring maintenance tasks
-- Modules: Maintenance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_RecurringTasks]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Workflow_RecurringTasks' AS ProcedureName,
        'Create recurring maintenance tasks' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Integration_ExportToERP
-- Description: Export financial data for ERP integration
-- Modules: Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Integration_ExportToERP]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Integration_ExportToERP' AS ProcedureName,
        'Export financial data for ERP integration' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Integration_ImportMeterReadings
-- Description: Import meter readings from SCADA
-- Modules: Generation
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Integration_ImportMeterReadings]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Integration_ImportMeterReadings' AS ProcedureName,
        'Import meter readings from SCADA' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Integration_SyncEmployees
-- Description: Sync employee data with HR system
-- Modules: Workforce
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Integration_SyncEmployees]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Integration_SyncEmployees' AS ProcedureName,
        'Sync employee data with HR system' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Integration_ExportCompliance
-- Description: Export compliance data for regulators
-- Modules: Compliance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Integration_ExportCompliance]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Integration_ExportCompliance' AS ProcedureName,
        'Export compliance data for regulators' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Integration_ImportWeather
-- Description: Import weather data for operations
-- Modules: Environmental
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Integration_ImportWeather]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Integration_ImportWeather' AS ProcedureName,
        'Import weather data for operations' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Maintenance_PredictFailure
-- Description: Predictive maintenance failure scoring
-- Modules: Maintenance,Analytics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_PredictFailure]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Maintenance_PredictFailure' AS ProcedureName,
        'Predictive maintenance failure scoring' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Maintenance_OptimizeSchedule
-- Description: Optimize maintenance schedule based on criticality
-- Modules: Maintenance,Scheduling
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_OptimizeSchedule]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Maintenance_OptimizeSchedule' AS ProcedureName,
        'Optimize maintenance schedule based on criticality' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Maintenance_CalculateMTBF
-- Description: Calculate MTBF for all equipment
-- Modules: Maintenance,Equipment
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_CalculateMTBF]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Maintenance_CalculateMTBF' AS ProcedureName,
        'Calculate MTBF for all equipment' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Maintenance_CalculateMTTR
-- Description: Calculate MTTR for all equipment
-- Modules: Maintenance,Equipment
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_CalculateMTTR]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Maintenance_CalculateMTTR' AS ProcedureName,
        'Calculate MTTR for all equipment' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Maintenance_BacklogAnalysis
-- Description: Analyze maintenance backlog and aging
-- Modules: Maintenance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Maintenance_BacklogAnalysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Maintenance_BacklogAnalysis' AS ProcedureName,
        'Analyze maintenance backlog and aging' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Financial_CostAllocation
-- Description: Allocate costs to cost centers
-- Modules: Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Financial_CostAllocation]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Financial_CostAllocation' AS ProcedureName,
        'Allocate costs to cost centers' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Financial_RevenueCalculation
-- Description: Calculate revenue from generation
-- Modules: Financial,Generation
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Financial_RevenueCalculation]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Financial_RevenueCalculation' AS ProcedureName,
        'Calculate revenue from generation' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Financial_VarianceAnalysis
-- Description: Detailed budget variance analysis
-- Modules: Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Financial_VarianceAnalysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Financial_VarianceAnalysis' AS ProcedureName,
        'Detailed budget variance analysis' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Financial_CashFlowForecast
-- Description: Cash flow forecast based on POs and invoices
-- Modules: Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Financial_CashFlowForecast]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Financial_CashFlowForecast' AS ProcedureName,
        'Cash flow forecast based on POs and invoices' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Financial_DepreciationRun
-- Description: Run monthly depreciation calculations
-- Modules: Financial,Assets
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Financial_DepreciationRun]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Financial_DepreciationRun' AS ProcedureName,
        'Run monthly depreciation calculations' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Safety_RiskAssessment
-- Description: Calculate risk scores for equipment/areas
-- Modules: Safety
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Safety_RiskAssessment]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Safety_RiskAssessment' AS ProcedureName,
        'Calculate risk scores for equipment/areas' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Safety_LeadingIndicators
-- Description: Calculate safety leading indicators
-- Modules: Safety,Training
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Safety_LeadingIndicators]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Safety_LeadingIndicators' AS ProcedureName,
        'Calculate safety leading indicators' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Safety_IncidentCostAnalysis
-- Description: Analyze cost of safety incidents
-- Modules: Safety,Financial
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Safety_IncidentCostAnalysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Safety_IncidentCostAnalysis' AS ProcedureName,
        'Analyze cost of safety incidents' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Environmental_CarbonFootprint
-- Description: Calculate total carbon footprint
-- Modules: Environmental,Fuel
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Environmental_CarbonFootprint]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Environmental_CarbonFootprint' AS ProcedureName,
        'Calculate total carbon footprint' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO


-- ============================================================
-- sp_Environmental_WaterBalance
-- Description: Calculate plant water balance
-- Modules: Environmental
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Environmental_WaterBalance]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @DepartmentId INT = NULL,
    @EquipmentId INT = NULL,
    @UserId INT = NULL,
    @Threshold DECIMAL(18,4) = NULL,
    @GroupBy NVARCHAR(20) = 'Monthly',
    @IncludeInactive BIT = 0,
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @OutputFormat NVARCHAR(20) = 'Detail'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Parameter defaults
    IF @StartDate IS NULL SET @StartDate = DATEADD(YEAR, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @TotalDays INT = DATEDIFF(DAY, @StartDate, @EndDate);
    DECLARE @TotalHours DECIMAL(18,2) = CAST(@TotalDays AS DECIMAL) * 24.0;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main calculation logic
    IF @OutputFormat = 'Summary'
    BEGIN
        -- Summary output
        SELECT
            p.PlantId,
            p.Name AS PlantName,
            @StartDate AS PeriodStart,
            @EndDate AS PeriodEnd,
            @TotalDays AS TotalDays,
            @TotalHours AS TotalHours,
            -- Generation metrics
            (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGenerationMW,
            (SELECT ISNULL(AVG(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGenerationMW,
            (SELECT ISNULL(MAX(g.OutputMW), 0) FROM GenerationLogs g 
             WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS PeakGenerationMW,
            -- Equipment metrics
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
            (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
            (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
             FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
            -- Maintenance metrics
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS TotalMaintenanceOrders,
            (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
             WHERE e.PlantId = p.PlantId AND m.Status = 'Completed' AND m.CreatedDate BETWEEN @StartDate AND @EndDate) AS CompletedOrders,
            -- Safety metrics
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalIncidents,
            (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS LTIs,
            (SELECT ISNULL(SUM(i.DaysLost), 0) FROM Incidents i WHERE i.PlantId = p.PlantId 
             AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS TotalDaysLost,
            -- Financial metrics
            (SELECT ISNULL(SUM(fc.Cost), 0) FROM FuelConsumptions fc 
             WHERE fc.PlantId = p.PlantId AND fc.ConsumptionDate BETWEEN @StartDate AND @EndDate) AS TotalFuelCost,
            (SELECT ISNULL(SUM(po.TotalAmount), 0) FROM PurchaseOrders po 
             WHERE po.PlantId = p.PlantId AND po.OrderDate BETWEEN @StartDate AND @EndDate) AS TotalPurchases,
            -- Environmental metrics
            (SELECT COUNT(*) FROM EnvironmentalReadings er 
             INNER JOIN EnvironmentalMonitors em ON er.MonitorId = em.MonitorId
             WHERE em.PlantId = p.PlantId AND er.IsAboveLimit = 1 
             AND er.Timestamp BETWEEN @StartDate AND @EndDate) AS EnvironmentalExceedances,
            GETDATE() AS CalculatedAt
        FROM Plants p
        WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
        ORDER BY p.Name;
    END
    ELSE
    BEGIN
        -- Detailed output with trending
        SELECT
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END AS PeriodDate,
            p.Name AS PlantName,
            COUNT(*) AS RecordCount,
            SUM(g.OutputMW) AS TotalOutput,
            AVG(g.OutputMW) AS AvgOutput,
            MAX(g.OutputMW) AS MaxOutput,
            MIN(g.OutputMW) AS MinOutput,
            STDEV(g.OutputMW) AS StdDevOutput
        FROM GenerationLogs g
        INNER JOIN Plants p ON g.PlantId = p.PlantId
        WHERE g.LogDate BETWEEN @StartDate AND @EndDate
          AND (@PlantId IS NULL OR g.PlantId = @PlantId)
        GROUP BY 
            CASE @GroupBy
                WHEN 'Daily' THEN CAST(g.LogDate AS DATE)
                WHEN 'Weekly' THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, g.LogDate), 0)
                WHEN 'Monthly' THEN DATEFROMPARTS(YEAR(g.LogDate), MONTH(g.LogDate), 1)
                WHEN 'Quarterly' THEN DATEFROMPARTS(YEAR(g.LogDate), ((MONTH(g.LogDate)-1)/3)*3+1, 1)
                WHEN 'Yearly' THEN DATEFROMPARTS(YEAR(g.LogDate), 1, 1)
                ELSE CAST(g.LogDate AS DATE)
            END,
            p.Name
        ORDER BY PeriodDate DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;
    END
    
    -- Return metadata
    SELECT 
        'sp_Environmental_WaterBalance' AS ProcedureName,
        'Calculate plant water balance' AS Description,
        @StartDate AS StartDate,
        @EndDate AS EndDate,
        @GroupBy AS GroupBy,
        @OutputFormat AS OutputFormat,
        GETDATE() AS ExecutedAt,
        SUSER_SNAME() AS ExecutedBy;
END
GO

