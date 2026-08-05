-- ============================================================
-- Business Logic Stored Procedures
-- Power Plant Operations Management System
-- Advanced reporting, analytics, and workflow procedures
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ============================================================
-- sp_Dashboard_GetPlantOverview: Plant overview dashboard data
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_GetPlantOverview]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Dashboard_GetSafetyKPIs: Safety key performance indicators
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_GetSafetyKPIs]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Dashboard_GetOperationalMetrics: Operational metrics summary
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_GetOperationalMetrics]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Dashboard_GetFinancialSummary: Financial summary dashboard
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_GetFinancialSummary]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Dashboard_GetAlerts: Active alerts and notifications
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_GetAlerts]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_EquipmentAvailability: Equipment availability analysis
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_EquipmentAvailability]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_MTBF_Analysis: Mean Time Between Failures
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_MTBF_Analysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_MTTR_Analysis: Mean Time To Repair analysis
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_MTTR_Analysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_CostAnalysis: Cost analysis by category and period
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_CostAnalysis]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_VendorScorecard: Vendor performance scorecard
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_VendorScorecard]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_InventoryValuation: Complete inventory valuation
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_InventoryValuation]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_FuelEfficiency: Fuel efficiency trend analysis
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_FuelEfficiency]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_EmissionsCompliance: Emissions compliance status
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_EmissionsCompliance]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_TrainingMatrix: Employee training compliance matrix
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_TrainingMatrix]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_AssetDepreciation: Asset depreciation schedule
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_AssetDepreciation]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_BudgetForecast: Budget forecast and projection
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_BudgetForecast]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_SafetyTrend: Safety incident trend analysis
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_SafetyTrend]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_WorkforceAnalytics: Workforce analytics dashboard
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_WorkforceAnalytics]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_MaintenanceBacklog: Maintenance work order backlog
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_MaintenanceBacklog]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Report_EnergyProduction: Energy production summary
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_EnergyProduction]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Workflow_ApproveLeaveRequest: Leave request approval workflow
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ApproveLeaveRequest]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Workflow_ApprovePurchaseOrder: PO approval workflow
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ApprovePurchaseOrder]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Workflow_CloseIncident: Incident closure workflow
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CloseIncident]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Workflow_CompleteMaintenanceOrder: Maintenance completion workflow
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CompleteMaintenanceOrder]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Workflow_ProcessInvoice: Invoice processing workflow
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ProcessInvoice]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Notification_SendBulk: Send bulk notifications
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Notification_SendBulk]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Notification_GetUnread: Get unread notifications for user
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Notification_GetUnread]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Notification_MarkAsRead: Mark notifications as read
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Notification_MarkAsRead]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Analytics_CalculateKPIs: Calculate and store KPI values
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_CalculateKPIs]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Analytics_GenerateMetrics: Generate performance metrics
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Analytics_GenerateMetrics]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Scheduler_GetUpcomingTasks: Get upcoming scheduled tasks
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Scheduler_GetUpcomingTasks]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Scheduler_CheckOverdue: Check for overdue items across all modules
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Scheduler_CheckOverdue]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Scheduler_GenerateRecurring: Generate recurring maintenance orders
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Scheduler_GenerateRecurring]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Data_ArchiveOldRecords: Archive records older than retention period
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Data_ArchiveOldRecords]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO


-- ============================================================
-- sp_Data_PurgeAuditLog: Purge old audit log entries
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Data_PurgeAuditLog]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Default date range if not specified
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Main result set
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Status AS PlantStatus,
        p.Location AS PlantLocation,
        COUNT(DISTINCT e.EquipmentId) AS TotalEquipment,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipment,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipment,
        SUM(CASE WHEN e.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenanceEquipment,
        COUNT(DISTINCT m.OrderId) AS TotalMaintenanceOrders,
        SUM(CASE WHEN m.Status = 'Open' THEN 1 ELSE 0 END) AS OpenOrders,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
        SUM(CASE WHEN m.DueDate < GETDATE() AND m.Status NOT IN ('Completed','Cancelled') THEN 1 ELSE 0 END) AS OverdueOrders,
        (SELECT SUM(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS TotalGeneration,
        (SELECT AVG(g.OutputMW) FROM GenerationLogs g WHERE g.PlantId = p.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate) AS AvgGeneration,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate) AS IncidentCount,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate AND i.LostTimeIncident = 1) AS LTICount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS AvailabilityPercent,
        @StartDate AS ReportStartDate,
        @EndDate AS ReportEndDate
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Status, p.Location
    ORDER BY p.Name
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
    
    -- Summary totals
    SELECT
        COUNT(DISTINCT p.PlantId) AS TotalPlants,
        SUM(CASE WHEN p.Status = 'Online' THEN 1 ELSE 0 END) AS OnlinePlants,
        SUM(CASE WHEN p.Status = 'Offline' THEN 1 ELSE 0 END) AS OfflinePlants,
        SUM(CASE WHEN p.Status = 'Maintenance' THEN 1 ELSE 0 END) AS MaintenancePlants,
        (SELECT COUNT(DISTINCT EquipmentId) FROM Equipment WHERE (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalEquipment,
        (SELECT SUM(OutputMW) FROM GenerationLogs WHERE LogDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalGenerationMW,
        (SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalIncidents,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE m.Status = 'Open' AND (@PlantId IS NULL OR e.PlantId = @PlantId)) AS OpenMaintenanceOrders,
        GETDATE() AS GeneratedAt
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId);
    
    -- Trend data (monthly)
    SELECT 
        YEAR(g.LogDate) AS Year,
        MONTH(g.LogDate) AS Month,
        DATENAME(MONTH, g.LogDate) AS MonthName,
        SUM(g.OutputMW) AS TotalOutput,
        AVG(g.OutputMW) AS AvgOutput,
        MAX(g.OutputMW) AS MaxOutput,
        MIN(g.OutputMW) AS MinOutput,
        COUNT(*) AS LogCount
    FROM [dbo].[GenerationLogs] g
    WHERE g.LogDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR g.PlantId = @PlantId)
    GROUP BY YEAR(g.LogDate), MONTH(g.LogDate), DATENAME(MONTH, g.LogDate)
    ORDER BY Year, Month;
    
    -- Top issues/alerts
    SELECT TOP 10
        'Overdue Maintenance' AS AlertType,
        m.Description AS Description,
        m.Priority,
        m.DueDate,
        DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
        e.Name AS EquipmentName,
        p.Name AS PlantName
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled')
      AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId)
    ORDER BY m.DueDate ASC;
END
GO

