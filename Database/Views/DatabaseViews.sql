-- ============================================================
-- Database Views
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER VIEW [dbo].[vw_IncidentSummary]
AS
SELECT 
    i.IncidentId, i.Title, i.IncidentDate, i.Severity, i.Status, i.Location,
    i.Category, i.IsNearMiss, i.OshaReportable, i.LostTimeIncident, i.DaysLost,
    p.Name AS PlantName, p.Location AS PlantLocation,
    e.Name AS EquipmentName,
    ru.FullName AS ReportedByName,
    au.FullName AS AssignedToName,
    DATEDIFF(DAY, i.IncidentDate, ISNULL(i.DateClosed, GETDATE())) AS DaysOpen,
    (SELECT COUNT(*) FROM IncidentWitnesses w WHERE w.IncidentId = i.IncidentId) AS WitnessCount,
    (SELECT COUNT(*) FROM SafetyActions sa WHERE sa.IncidentId = i.IncidentId) AS ActionCount
FROM [dbo].[Incidents] i
INNER JOIN [dbo].[Plants] p ON i.PlantId = p.PlantId
LEFT JOIN [dbo].[Equipment] e ON i.EquipmentId = e.EquipmentId
INNER JOIN [dbo].[Users] ru ON i.ReportedByUserId = ru.UserId
LEFT JOIN [dbo].[Users] au ON i.AssignedToUserId = au.UserId;
GO

CREATE OR ALTER VIEW [dbo].[vw_EquipmentStatus]
AS
SELECT 
    e.EquipmentId, e.Name, e.Type, e.SerialNumber, e.Status,
    e.Capacity, e.InstalledDate, e.LastMaintenanceDate,
    p.Name AS PlantName, p.PlantId,
    (SELECT COUNT(*) FROM MaintenanceOrders m WHERE m.EquipmentId = e.EquipmentId AND m.Status = 'Open') AS OpenWorkOrders,
    (SELECT TOP 1 m.DueDate FROM MaintenanceOrders m WHERE m.EquipmentId = e.EquipmentId AND m.Status = 'Open' ORDER BY m.DueDate) AS NextMaintenanceDue,
    DATEDIFF(DAY, e.LastMaintenanceDate, GETDATE()) AS DaysSinceLastMaintenance
FROM [dbo].[Equipment] e
INNER JOIN [dbo].[Plants] p ON e.PlantId = p.PlantId;
GO

CREATE OR ALTER VIEW [dbo].[vw_EmployeeDirectory]
AS
SELECT 
    emp.EmployeeId, emp.EmployeeNumber,
    emp.FirstName + ' ' + emp.LastName AS FullName,
    emp.Email, emp.Phone, emp.Mobile,
    emp.JobTitle, emp.Status, emp.EmploymentType,
    emp.HireDate,
    DATEDIFF(YEAR, emp.HireDate, GETDATE()) AS YearsOfService,
    d.Name AS DepartmentName, d.Code AS DepartmentCode,
    p.Name AS PlantName,
    sup.FirstName + ' ' + sup.LastName AS SupervisorName,
    (SELECT COUNT(*) FROM EmployeeCertifications ec WHERE ec.EmployeeId = emp.EmployeeId AND ec.Status = 'Active') AS ActiveCerts,
    (SELECT COUNT(*) FROM EmployeeCertifications ec WHERE ec.EmployeeId = emp.EmployeeId AND ec.ExpiryDate < DATEADD(DAY, 30, GETDATE())) AS ExpiringCerts
FROM [dbo].[Employees] emp
INNER JOIN [dbo].[Departments] d ON emp.DepartmentId = d.DepartmentId
INNER JOIN [dbo].[Plants] p ON emp.PlantId = p.PlantId
LEFT JOIN [dbo].[Employees] sup ON emp.SupervisorId = sup.EmployeeId;
GO

CREATE OR ALTER VIEW [dbo].[vw_InventoryAlerts]
AS
SELECT 
    sp.PartId, sp.PartNumber, sp.Name, sp.Category,
    sp.QuantityOnHand, sp.ReorderPoint, sp.MinimumStockLevel,
    sp.UnitCost, sp.QuantityOnHand * sp.UnitCost AS StockValue,
    sp.IsCritical, sp.ABCClassification,
    sp.LeadTimeDays, sp.LastPurchaseDate,
    w.Name AS WarehouseName,
    CASE 
        WHEN sp.QuantityOnHand <= 0 THEN 'Out of Stock'
        WHEN sp.QuantityOnHand <= sp.ReorderPoint THEN 'Reorder Required'
        WHEN sp.QuantityOnHand <= sp.MinimumStockLevel THEN 'Low Stock'
        ELSE 'OK'
    END AS AlertLevel
FROM [dbo].[SpareParts] sp
INNER JOIN [dbo].[Warehouses] w ON sp.WarehouseId = w.WarehouseId
WHERE sp.IsActive = 1
  AND sp.QuantityOnHand <= sp.MinimumStockLevel;
GO

CREATE OR ALTER VIEW [dbo].[vw_FuelTankLevels]
AS
SELECT 
    ft.TankId, ft.TankNumber, ft.Name, ft.FuelType,
    ft.TotalCapacity, ft.CurrentLevel, ft.MinimumLevel,
    ft.Status, ft.Location,
    CAST(ft.CurrentLevel * 100.0 / NULLIF(ft.TotalCapacity, 0) AS DECIMAL(5,2)) AS FillPercentage,
    CASE 
        WHEN ft.CurrentLevel <= ft.MinimumLevel THEN 'Critical'
        WHEN ft.CurrentLevel <= ft.MinimumLevel * 1.5 THEN 'Low'
        WHEN ft.CurrentLevel >= ft.MaximumFillLevel * 0.9 THEN 'Near Full'
        ELSE 'Normal'
    END AS LevelStatus,
    p.Name AS PlantName,
    (SELECT TOP 1 fd.DeliveryDate FROM FuelDeliveries fd WHERE fd.TankId = ft.TankId ORDER BY fd.DeliveryDate DESC) AS LastDeliveryDate,
    (SELECT SUM(fc.QuantityConsumed) FROM FuelConsumptions fc WHERE fc.TankId = ft.TankId AND fc.ConsumptionDate >= DATEADD(DAY, -7, GETDATE())) AS Last7DaysConsumption
FROM [dbo].[FuelTanks] ft
INNER JOIN [dbo].[Plants] p ON ft.PlantId = p.PlantId;
GO

CREATE OR ALTER VIEW [dbo].[vw_ComplianceOverview]
AS
SELECT 
    rr.RequirementId, rr.RequirementCode, rr.Title,
    rr.RegulatoryBody, rr.Category, rr.Status,
    rr.ComplianceDueDate, rr.RiskLevel, rr.PenaltyAmount,
    u.FullName AS ResponsiblePerson,
    CASE 
        WHEN rr.Status = 'Compliant' THEN 'Compliant'
        WHEN rr.ComplianceDueDate < GETDATE() THEN 'Overdue'
        WHEN rr.ComplianceDueDate < DATEADD(DAY, 30, GETDATE()) THEN 'Due Soon'
        ELSE 'On Track'
    END AS ComplianceRisk,
    (SELECT COUNT(*) FROM ComplianceAudits ca WHERE ca.RequirementId = rr.RequirementId) AS TotalAudits,
    (SELECT TOP 1 ca.OverallRating FROM ComplianceAudits ca WHERE ca.RequirementId = rr.RequirementId ORDER BY ca.EndDate DESC) AS LastAuditRating
FROM [dbo].[RegulatoryRequirements] rr
LEFT JOIN [dbo].[Users] u ON rr.ResponsibleUserId = u.UserId;
GO

CREATE OR ALTER VIEW [dbo].[vw_ActivePermits]
AS
SELECT 
    sp.PermitId, sp.PermitNumber, sp.PermitType,
    sp.WorkDescription, sp.Status, sp.Location,
    sp.IssueDate, sp.ExpiryDate,
    DATEDIFF(HOUR, GETDATE(), sp.ExpiryDate) AS HoursRemaining,
    sp.IsHotWork, sp.IsConfinedSpace, sp.IsWorkingAtHeights,
    sp.GasTestingRequired, sp.ElectricalIsolationRequired,
    p.Name AS PlantName,
    req.FullName AS RequestedByName,
    appr.FullName AS ApprovedByName
FROM [dbo].[SafetyPermits] sp
INNER JOIN [dbo].[Plants] p ON sp.PlantId = p.PlantId
INNER JOIN [dbo].[Users] req ON sp.RequestedByUserId = req.UserId
LEFT JOIN [dbo].[Users] appr ON sp.ApprovedByUserId = appr.UserId
WHERE sp.Status IN ('Active', 'Approved')
  AND sp.ExpiryDate > GETDATE();
GO

CREATE OR ALTER VIEW [dbo].[vw_VendorScorecard]
AS
SELECT 
    v.VendorId, v.VendorCode, v.CompanyName,
    v.Category, v.Status, v.IsPreferred,
    (SELECT AVG(vp.OverallScore) FROM VendorPerformances vp WHERE vp.VendorId = v.VendorId) AS AvgOverallScore,
    (SELECT AVG(vp.QualityScore) FROM VendorPerformances vp WHERE vp.VendorId = v.VendorId) AS AvgQualityScore,
    (SELECT AVG(vp.DeliveryScore) FROM VendorPerformances vp WHERE vp.VendorId = v.VendorId) AS AvgDeliveryScore,
    (SELECT AVG(vp.OnTimeDeliveryRate) FROM VendorPerformances vp WHERE vp.VendorId = v.VendorId) AS AvgOnTimeRate,
    (SELECT COUNT(*) FROM PurchaseOrders po WHERE po.VendorId = v.VendorId) AS TotalPurchaseOrders,
    (SELECT SUM(po.TotalAmount) FROM PurchaseOrders po WHERE po.VendorId = v.VendorId) AS TotalSpend,
    v.CurrentBalance,
    v.Rating
FROM [dbo].[Vendors] v;
GO

CREATE OR ALTER VIEW [dbo].[vw_TrainingMatrix]
AS
SELECT 
    emp.EmployeeId, emp.EmployeeNumber,
    emp.FirstName + ' ' + emp.LastName AS EmployeeName,
    emp.JobTitle,
    d.Name AS Department,
    tc.CourseId, tc.CourseCode, tc.Title AS CourseName,
    tc.IsMandatory, tc.RecertificationMonths,
    tr.Status AS TrainingStatus,
    tr.CompletionDate,
    tr.CertificateExpiry,
    CASE 
        WHEN tr.Status = 'Completed' AND (tr.CertificateExpiry IS NULL OR tr.CertificateExpiry > GETDATE()) THEN 'Current'
        WHEN tr.Status = 'Completed' AND tr.CertificateExpiry <= GETDATE() THEN 'Expired'
        WHEN tr.Status = 'InProgress' THEN 'In Progress'
        WHEN tr.Status IS NULL AND tc.IsMandatory = 1 THEN 'Not Started (Required)'
        ELSE 'Not Started'
    END AS ComplianceStatus
FROM [dbo].[Employees] emp
INNER JOIN [dbo].[Departments] d ON emp.DepartmentId = d.DepartmentId
CROSS JOIN [dbo].[TrainingCourses] tc
LEFT JOIN [dbo].[TrainingRecords] tr ON emp.EmployeeId = tr.EmployeeId AND tc.CourseId = tr.CourseId
WHERE emp.Status = 'Active' AND tc.IsActive = 1;
GO

PRINT 'Database views created (10 views).'
GO
