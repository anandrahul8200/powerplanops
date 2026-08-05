-- ============================================================
-- Reporting Stored Procedures
-- Power Plant Operations Management System
-- Comprehensive reporting procedures for all modules
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- SP: sp_Report_PlantPerformanceSummary
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_PlantPerformanceSummary]
    @PlantId INT = NULL,
    @StartDate DATETIME,
    @EndDate DATETIME
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        p.PlantId,
        p.Name AS PlantName,
        p.Location,
        p.Status AS PlantStatus,
        COUNT(DISTINCT g.LogId) AS GenerationLogCount,
        SUM(g.OutputMW) AS TotalOutputMW,
        AVG(g.OutputMW) AS AvgOutputMW,
        MAX(g.OutputMW) AS MaxOutputMW,
        COUNT(DISTINCT i.IncidentId) AS IncidentCount,
        COUNT(DISTINCT m.OrderId) AS MaintenanceOrderCount,
        SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedMaintenanceOrders,
        COUNT(DISTINCT e.EquipmentId) AS EquipmentCount,
        SUM(CASE WHEN e.Status = 'Running' THEN 1 ELSE 0 END) AS RunningEquipmentCount,
        SUM(CASE WHEN e.Status = 'Stopped' THEN 1 ELSE 0 END) AS StoppedEquipmentCount,
        CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(DISTINCT e.EquipmentId), 0) * 100 AS DECIMAL(5,2)) AS EquipmentAvailabilityPct
    FROM [dbo].[Plants] p
    LEFT JOIN [dbo].[GenerationLogs] g ON p.PlantId = g.PlantId AND g.LogDate BETWEEN @StartDate AND @EndDate
    LEFT JOIN [dbo].[Incidents] i ON p.PlantId = i.PlantId AND i.IncidentDate BETWEEN @StartDate AND @EndDate
    LEFT JOIN [dbo].[MaintenanceOrders] m ON m.EquipmentId IN (SELECT EquipmentId FROM Equipment WHERE PlantId = p.PlantId)
    LEFT JOIN [dbo].[Equipment] e ON p.PlantId = e.PlantId
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    GROUP BY p.PlantId, p.Name, p.Location, p.Status
    ORDER BY p.Name;
END
GO

-- ============================================================
-- SP: sp_Report_SafetyDashboard
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_SafetyDashboard]
    @PlantId INT = NULL,
    @Year INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @Year IS NULL SET @Year = YEAR(GETDATE());
    
    DECLARE @StartDate DATETIME = DATEFROMPARTS(@Year, 1, 1);
    DECLARE @EndDate DATETIME = DATEFROMPARTS(@Year, 12, 31);
    
    -- KPI Summary
    SELECT 
        COUNT(*) AS TotalIncidents,
        SUM(CASE WHEN IsNearMiss = 1 THEN 1 ELSE 0 END) AS NearMisses,
        SUM(CASE WHEN LostTimeIncident = 1 THEN 1 ELSE 0 END) AS LTIs,
        SUM(ISNULL(DaysLost, 0)) AS TotalDaysLost,
        SUM(CASE WHEN OshaReportable = 1 THEN 1 ELSE 0 END) AS OshaReportable,
        DATEDIFF(DAY, MAX(IncidentDate), GETDATE()) AS DaysSinceLastIncident,
        AVG(DATEDIFF(DAY, IncidentDate, ISNULL(DateClosed, GETDATE()))) AS AvgClosureTimeDays
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate;
    
    -- Monthly trend
    SELECT 
        MONTH(IncidentDate) AS MonthNum,
        DATENAME(MONTH, IncidentDate) AS MonthName,
        COUNT(*) AS IncidentCount,
        SUM(CASE WHEN LostTimeIncident = 1 THEN 1 ELSE 0 END) AS LTICount,
        SUM(CASE WHEN IsNearMiss = 1 THEN 1 ELSE 0 END) AS NearMissCount
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate
    GROUP BY MONTH(IncidentDate), DATENAME(MONTH, IncidentDate)
    ORDER BY MONTH(IncidentDate);
    
    -- Severity breakdown
    SELECT 
        Severity,
        COUNT(*) AS Count,
        CAST(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM Incidents WHERE IncidentDate BETWEEN @StartDate AND @EndDate AND (@PlantId IS NULL OR PlantId = @PlantId)), 0) AS DECIMAL(5,2)) AS Percentage
    FROM [dbo].[Incidents]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND IncidentDate BETWEEN @StartDate AND @EndDate
    GROUP BY Severity;
    
    -- Active permits
    SELECT COUNT(*) AS ActivePermits
    FROM [dbo].[SafetyPermits]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND Status = 'Active'
      AND ExpiryDate > GETDATE();
    
    -- Upcoming inspections
    SELECT TOP 10
        InspectionId, Title, ScheduledDate, InspectionType
    FROM [dbo].[SafetyInspections]
    WHERE (@PlantId IS NULL OR PlantId = @PlantId)
      AND Status = 'Scheduled'
      AND ScheduledDate > GETDATE()
    ORDER BY ScheduledDate;
END
GO

-- ============================================================
-- SP: sp_Report_MaintenanceOverview
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_MaintenanceOverview]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -3, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    -- Summary by status
    SELECT 
        Status,
        Priority,
        COUNT(*) AS OrderCount,
        AVG(DATEDIFF(DAY, CreatedDate, ISNULL(CompletedDate, GETDATE()))) AS AvgCompletionDays
    FROM [dbo].[MaintenanceOrders] m
    INNER JOIN [dbo].[Equipment] e ON m.EquipmentId = e.EquipmentId
    WHERE (@PlantId IS NULL OR e.PlantId = @PlantId)
      AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    GROUP BY Status, Priority
    ORDER BY Status, Priority;
    
    -- Overdue orders
    SELECT 
        m.OrderId,
        m.Description,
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
    ORDER BY m.DueDate;
    
    -- Equipment reliability (MTBF)
    SELECT TOP 20
        e.EquipmentId,
        e.Name AS EquipmentName,
        COUNT(m.OrderId) AS FailureCount,
        DATEDIFF(DAY, MIN(m.CreatedDate), MAX(m.CreatedDate)) / NULLIF(COUNT(m.OrderId) - 1, 0) AS MTBF_Days
    FROM [dbo].[Equipment] e
    LEFT JOIN [dbo].[MaintenanceOrders] m ON e.EquipmentId = m.EquipmentId
        AND m.CreatedDate BETWEEN @StartDate AND @EndDate
    WHERE (@PlantId IS NULL OR e.PlantId = @PlantId)
    GROUP BY e.EquipmentId, e.Name
    HAVING COUNT(m.OrderId) > 1
    ORDER BY COUNT(m.OrderId) DESC;
END
GO

-- ============================================================
-- SP: sp_Report_EmployeeHours
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_EmployeeHours]
    @PlantId INT = NULL,
    @DepartmentId INT = NULL,
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        emp.EmployeeId,
        emp.EmployeeNumber,
        emp.FirstName + ' ' + emp.LastName AS FullName,
        emp.JobTitle,
        d.Name AS DepartmentName,
        SUM(t.HoursWorked) AS TotalHoursWorked,
        SUM(t.OvertimeHours) AS TotalOvertimeHours,
        COUNT(DISTINCT t.EntryDate) AS DaysWorked,
        AVG(t.HoursWorked) AS AvgHoursPerDay,
        SUM(CASE WHEN t.Status = 'Approved' THEN t.HoursWorked ELSE 0 END) AS ApprovedHours,
        SUM(CASE WHEN t.Status = 'Pending' THEN t.HoursWorked ELSE 0 END) AS PendingHours
    FROM [dbo].[Employees] emp
    INNER JOIN [dbo].[Departments] d ON emp.DepartmentId = d.DepartmentId
    LEFT JOIN [dbo].[TimeEntries] t ON emp.EmployeeId = t.EmployeeId
        AND t.EntryDate BETWEEN @StartDate AND @EndDate
    WHERE emp.Status = 'Active'
      AND (@PlantId IS NULL OR emp.PlantId = @PlantId)
      AND (@DepartmentId IS NULL OR emp.DepartmentId = @DepartmentId)
    GROUP BY emp.EmployeeId, emp.EmployeeNumber, emp.FirstName, emp.LastName, emp.JobTitle, d.Name
    ORDER BY FullName;
END
GO

-- ============================================================
-- SP: sp_Report_InventoryStatus
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_InventoryStatus]
    @WarehouseId INT = NULL,
    @CategoryFilter NVARCHAR(100) = NULL,
    @ShowBelowReorder BIT = 0,
    @ShowCriticalOnly BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        sp.PartId,
        sp.PartNumber,
        sp.Name,
        sp.Category,
        sp.SubCategory,
        sp.QuantityOnHand,
        sp.MinimumStockLevel,
        sp.MaximumStockLevel,
        sp.ReorderPoint,
        sp.ReorderQuantity,
        sp.UnitCost,
        sp.QuantityOnHand * sp.UnitCost AS StockValue,
        sp.IsCritical,
        sp.ABCClassification,
        sp.LeadTimeDays,
        sp.LastPurchaseDate,
        sp.LastUsedDate,
        w.Name AS WarehouseName,
        sp.StorageLocation,
        sp.BinNumber,
        CASE 
            WHEN sp.QuantityOnHand <= 0 THEN 'Out of Stock'
            WHEN sp.QuantityOnHand <= sp.ReorderPoint THEN 'Below Reorder Point'
            WHEN sp.QuantityOnHand <= sp.MinimumStockLevel THEN 'Low Stock'
            ELSE 'Adequate'
        END AS StockStatus
    FROM [dbo].[SpareParts] sp
    INNER JOIN [dbo].[Warehouses] w ON sp.WarehouseId = w.WarehouseId
    WHERE sp.IsActive = 1
      AND (@WarehouseId IS NULL OR sp.WarehouseId = @WarehouseId)
      AND (@CategoryFilter IS NULL OR sp.Category = @CategoryFilter)
      AND (@ShowBelowReorder = 0 OR sp.QuantityOnHand <= sp.ReorderPoint)
      AND (@ShowCriticalOnly = 0 OR sp.IsCritical = 1)
    ORDER BY 
        CASE WHEN sp.QuantityOnHand <= sp.ReorderPoint THEN 0 ELSE 1 END,
        sp.Category, sp.Name;
    
    -- Summary statistics
    SELECT 
        COUNT(*) AS TotalParts,
        SUM(sp.QuantityOnHand * sp.UnitCost) AS TotalStockValue,
        SUM(CASE WHEN sp.QuantityOnHand <= sp.ReorderPoint THEN 1 ELSE 0 END) AS BelowReorderCount,
        SUM(CASE WHEN sp.QuantityOnHand <= 0 THEN 1 ELSE 0 END) AS OutOfStockCount,
        SUM(CASE WHEN sp.IsCritical = 1 AND sp.QuantityOnHand <= sp.ReorderPoint THEN 1 ELSE 0 END) AS CriticalBelowReorder
    FROM [dbo].[SpareParts] sp
    WHERE sp.IsActive = 1
      AND (@WarehouseId IS NULL OR sp.WarehouseId = @WarehouseId);
END
GO

-- ============================================================
-- SP: sp_Report_FuelConsumptionAnalysis
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_FuelConsumptionAnalysis]
    @PlantId INT = NULL,
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Daily consumption
    SELECT 
        fc.ConsumptionDate,
        ft.Name AS TankName,
        ft.FuelType,
        fc.QuantityConsumed,
        fc.Cost,
        fc.EnergyOutput,
        fc.EfficiencyRate,
        fc.HeatRate,
        fc.RunningHours,
        fc.LoadFactor,
        CASE WHEN fc.RunningHours > 0 
             THEN fc.QuantityConsumed / fc.RunningHours 
             ELSE 0 END AS ConsumptionPerHour,
        p.Name AS PlantName
    FROM [dbo].[FuelConsumptions] fc
    INNER JOIN [dbo].[FuelTanks] ft ON fc.TankId = ft.TankId
    INNER JOIN [dbo].[Plants] p ON fc.PlantId = p.PlantId
    WHERE fc.ConsumptionDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR fc.PlantId = @PlantId)
    ORDER BY fc.ConsumptionDate DESC;
    
    -- Monthly summary
    SELECT 
        YEAR(fc.ConsumptionDate) AS Year,
        MONTH(fc.ConsumptionDate) AS Month,
        ft.FuelType,
        SUM(fc.QuantityConsumed) AS TotalConsumed,
        SUM(fc.Cost) AS TotalCost,
        AVG(fc.EfficiencyRate) AS AvgEfficiency,
        AVG(fc.HeatRate) AS AvgHeatRate,
        SUM(fc.EnergyOutput) AS TotalEnergyOutput
    FROM [dbo].[FuelConsumptions] fc
    INNER JOIN [dbo].[FuelTanks] ft ON fc.TankId = ft.TankId
    WHERE fc.ConsumptionDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR fc.PlantId = @PlantId)
    GROUP BY YEAR(fc.ConsumptionDate), MONTH(fc.ConsumptionDate), ft.FuelType
    ORDER BY Year, Month;
END
GO

-- ============================================================
-- SP: sp_Report_ComplianceStatus
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_ComplianceStatus]
    @PlantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Requirements status
    SELECT 
        rr.RequirementId,
        rr.RequirementCode,
        rr.Title,
        rr.RegulatoryBody,
        rr.Category,
        rr.Status,
        rr.ComplianceDueDate,
        rr.RiskLevel,
        rr.PenaltyAmount,
        CASE 
            WHEN rr.ComplianceDueDate < GETDATE() AND rr.Status <> 'Compliant' THEN 'Overdue'
            WHEN rr.ComplianceDueDate < DATEADD(DAY, 30, GETDATE()) AND rr.Status <> 'Compliant' THEN 'Due Soon'
            ELSE 'On Track'
        END AS ComplianceRisk,
        u.FullName AS ResponsiblePerson,
        (SELECT COUNT(*) FROM ComplianceAudits ca WHERE ca.RequirementId = rr.RequirementId) AS AuditCount,
        (SELECT MAX(ca.EndDate) FROM ComplianceAudits ca WHERE ca.RequirementId = rr.RequirementId) AS LastAuditDate
    FROM [dbo].[RegulatoryRequirements] rr
    LEFT JOIN [dbo].[Users] u ON rr.ResponsibleUserId = u.UserId
    WHERE (@PlantId IS NULL OR rr.PlantId = @PlantId OR rr.ApplicableToAllPlants = 1)
    ORDER BY 
        CASE WHEN rr.ComplianceDueDate < GETDATE() AND rr.Status <> 'Compliant' THEN 0 ELSE 1 END,
        rr.ComplianceDueDate;
    
    -- Audit findings summary
    SELECT 
        af.Severity,
        af.Status,
        COUNT(*) AS Count
    FROM [dbo].[AuditFindings] af
    INNER JOIN [dbo].[ComplianceAudits] ca ON af.AuditId = ca.AuditId
    WHERE (@PlantId IS NULL OR ca.PlantId = @PlantId)
    GROUP BY af.Severity, af.Status
    ORDER BY af.Severity, af.Status;
END
GO

-- ============================================================
-- SP: sp_Report_EnvironmentalCompliance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_EnvironmentalCompliance]
    @PlantId INT = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    
    -- Monitor status
    SELECT 
        em.MonitorId,
        em.MonitorCode,
        em.Name,
        em.MonitorType,
        em.ParameterMeasured,
        em.UnitOfMeasure,
        em.Status,
        em.CurrentReading,
        em.RegulatoryLimit,
        em.WarningThreshold,
        em.LastReadingDate,
        CASE 
            WHEN em.CurrentReading > em.RegulatoryLimit THEN 'Violation'
            WHEN em.CurrentReading > em.WarningThreshold THEN 'Warning'
            ELSE 'Normal'
        END AS ComplianceStatus,
        p.Name AS PlantName
    FROM [dbo].[EnvironmentalMonitors] em
    INNER JOIN [dbo].[Plants] p ON em.PlantId = p.PlantId
    WHERE (@PlantId IS NULL OR em.PlantId = @PlantId)
    ORDER BY 
        CASE WHEN em.CurrentReading > em.RegulatoryLimit THEN 0
             WHEN em.CurrentReading > em.WarningThreshold THEN 1
             ELSE 2 END,
        em.Name;
    
    -- Exceedance history
    SELECT 
        er.ReadingId,
        em.Name AS MonitorName,
        em.ParameterMeasured,
        er.Value,
        em.RegulatoryLimit,
        er.Timestamp,
        er.Value - em.RegulatoryLimit AS Exceedance
    FROM [dbo].[EnvironmentalReadings] er
    INNER JOIN [dbo].[EnvironmentalMonitors] em ON er.MonitorId = em.MonitorId
    WHERE er.IsAboveLimit = 1
      AND er.Timestamp BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR em.PlantId = @PlantId)
    ORDER BY er.Timestamp DESC;
    
    -- Water usage summary
    SELECT 
        wu.WaterSource,
        wu.UsageType,
        SUM(wu.Volume) AS TotalVolume,
        AVG(wu.PHLevel) AS AvgPH,
        SUM(wu.Cost) AS TotalCost
    FROM [dbo].[WaterUsage] wu
    WHERE wu.UsageDate BETWEEN @StartDate AND @EndDate
      AND (@PlantId IS NULL OR wu.PlantId = @PlantId)
    GROUP BY wu.WaterSource, wu.UsageType;
END
GO

-- ============================================================
-- SP: sp_Report_TrainingCompliance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_TrainingCompliance]
    @PlantId INT = NULL,
    @DepartmentId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Employee training status
    SELECT 
        emp.EmployeeId,
        emp.EmployeeNumber,
        emp.FirstName + ' ' + emp.LastName AS FullName,
        emp.JobTitle,
        d.Name AS Department,
        COUNT(DISTINCT tr.CourseId) AS CoursesCompleted,
        SUM(tr.HoursCompleted) AS TotalTrainingHours,
        (SELECT COUNT(*) FROM TrainingCourses tc WHERE tc.IsMandatory = 1) AS TotalMandatoryCourses,
        (SELECT COUNT(DISTINCT tr2.CourseId) FROM TrainingRecords tr2 
         INNER JOIN TrainingCourses tc2 ON tr2.CourseId = tc2.CourseId
         WHERE tr2.EmployeeId = emp.EmployeeId AND tc2.IsMandatory = 1 AND tr2.Status = 'Completed') AS MandatoryCoursesCompleted,
        (SELECT COUNT(*) FROM EmployeeCertifications ec 
         WHERE ec.EmployeeId = emp.EmployeeId AND ec.Status = 'Active') AS ActiveCertifications,
        (SELECT COUNT(*) FROM EmployeeCertifications ec 
         WHERE ec.EmployeeId = emp.EmployeeId AND ec.ExpiryDate < DATEADD(DAY, 30, GETDATE()) AND ec.Status = 'Active') AS ExpiringCertifications
    FROM [dbo].[Employees] emp
    INNER JOIN [dbo].[Departments] d ON emp.DepartmentId = d.DepartmentId
    LEFT JOIN [dbo].[TrainingRecords] tr ON emp.EmployeeId = tr.EmployeeId AND tr.Status = 'Completed'
    WHERE emp.Status = 'Active'
      AND (@PlantId IS NULL OR emp.PlantId = @PlantId)
      AND (@DepartmentId IS NULL OR emp.DepartmentId = @DepartmentId)
    GROUP BY emp.EmployeeId, emp.EmployeeNumber, emp.FirstName, emp.LastName, emp.JobTitle, d.Name
    ORDER BY FullName;
END
GO

-- ============================================================
-- SP: sp_Report_BudgetVariance
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Report_BudgetVariance]
    @PlantId INT = NULL,
    @FiscalYear INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @FiscalYear IS NULL SET @FiscalYear = YEAR(GETDATE());
    
    SELECT 
        b.BudgetId,
        b.BudgetCode,
        b.Name AS BudgetName,
        b.BudgetType,
        b.Status,
        b.TotalBudgetAmount,
        b.AllocatedAmount,
        b.SpentAmount,
        b.RemainingAmount,
        b.VariancePercent,
        CASE 
            WHEN b.VariancePercent > 10 THEN 'Over Budget'
            WHEN b.VariancePercent > 5 THEN 'At Risk'
            ELSE 'On Track'
        END AS BudgetStatus,
        p.Name AS PlantName
    FROM [dbo].[Budgets] b
    INNER JOIN [dbo].[Plants] p ON b.PlantId = p.PlantId
    WHERE b.FiscalYear = @FiscalYear
      AND (@PlantId IS NULL OR b.PlantId = @PlantId)
    ORDER BY b.VariancePercent DESC;
    
    -- Line item details
    SELECT 
        bli.LineItemId,
        b.Name AS BudgetName,
        bli.Description,
        bli.Category,
        bli.BudgetedAmount,
        bli.ActualAmount,
        bli.Variance,
        bli.GLAccount,
        bli.CostCenter
    FROM [dbo].[BudgetLineItems] bli
    INNER JOIN [dbo].[Budgets] b ON bli.BudgetId = b.BudgetId
    WHERE b.FiscalYear = @FiscalYear
      AND (@PlantId IS NULL OR b.PlantId = @PlantId)
      AND ABS(bli.Variance) > 0
    ORDER BY ABS(bli.Variance) DESC;
END
GO

PRINT 'Reporting stored procedures created (8 additional reporting SPs).'
GO
