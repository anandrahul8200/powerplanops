-- ============================================================
-- Scalar and Table-Valued Functions
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetPlantAvailability](@PlantId INT, @StartDate DATE, @EndDate DATE)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @TotalHours DECIMAL(18,2) = DATEDIFF(HOUR, @StartDate, @EndDate);
    DECLARE @DowntimeHours DECIMAL(18,2);
    SELECT @DowntimeHours = ISNULL(SUM(DATEDIFF(HOUR, m.CreatedDate, ISNULL(m.CompletedDate, GETDATE()))), 0)
    FROM MaintenanceOrders m
    INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
    WHERE e.PlantId = @PlantId AND m.CreatedDate BETWEEN @StartDate AND @EndDate AND m.Priority = 'Critical';
    RETURN CASE WHEN @TotalHours > 0 THEN ((@TotalHours - @DowntimeHours) / @TotalHours) * 100 ELSE 100 END;
END
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetEquipmentMTBF](@EquipmentId INT, @Months INT = 12)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @FailureCount INT;
    DECLARE @StartDate DATE = DATEADD(MONTH, -@Months, GETDATE());
    SELECT @FailureCount = COUNT(*) FROM MaintenanceOrders WHERE EquipmentId = @EquipmentId AND CreatedDate >= @StartDate AND Priority IN ('High', 'Critical');
    RETURN CASE WHEN @FailureCount > 1 THEN CAST(@Months * 30 AS DECIMAL(10,2)) / @FailureCount ELSE @Months * 30 END;
END
GO

CREATE OR ALTER FUNCTION [dbo].[fn_CalculateOvertimeHours](@EmployeeId INT, @WeekStartDate DATE)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @TotalHours DECIMAL(10,2);
    DECLARE @WeekEndDate DATE = DATEADD(DAY, 7, @WeekStartDate);
    SELECT @TotalHours = ISNULL(SUM(HoursWorked), 0) FROM TimeEntries WHERE EmployeeId = @EmployeeId AND EntryDate BETWEEN @WeekStartDate AND @WeekEndDate;
    RETURN CASE WHEN @TotalHours > 40 THEN @TotalHours - 40 ELSE 0 END;
END
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetFuelCostPerMWh](@PlantId INT, @StartDate DATE, @EndDate DATE)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @TotalCost DECIMAL(18,2);
    DECLARE @TotalMWh DECIMAL(18,2);
    SELECT @TotalCost = ISNULL(SUM(Cost), 0), @TotalMWh = ISNULL(SUM(EnergyOutput), 0)
    FROM FuelConsumptions WHERE PlantId = @PlantId AND ConsumptionDate BETWEEN @StartDate AND @EndDate;
    RETURN CASE WHEN @TotalMWh > 0 THEN @TotalCost / @TotalMWh ELSE 0 END;
END
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetEmployeeLeaveBalance](@EmployeeId INT, @LeaveType NVARCHAR(50), @Year INT)
RETURNS DECIMAL(5,1)
AS
BEGIN
    DECLARE @Entitlement DECIMAL(5,1) = 20; -- Default annual entitlement
    DECLARE @Used DECIMAL(5,1);
    SELECT @Used = ISNULL(SUM(TotalDays), 0) FROM LeaveRequests WHERE EmployeeId = @EmployeeId AND LeaveType = @LeaveType AND YEAR(StartDate) = @Year AND Status = 'Approved';
    RETURN @Entitlement - @Used;
END
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetInventoryValue](@WarehouseId INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Value DECIMAL(18,2);
    SELECT @Value = ISNULL(SUM(QuantityOnHand * UnitCost), 0) FROM SpareParts WHERE WarehouseId = @WarehouseId AND IsActive = 1;
    RETURN @Value;
END
GO

-- Table-Valued Functions
CREATE OR ALTER FUNCTION [dbo].[fn_GetExpiringCertifications](@DaysAhead INT = 30)
RETURNS TABLE
AS
RETURN
    SELECT ec.CertificationId, ec.CertificationName, ec.ExpiryDate,
           emp.EmployeeNumber, emp.FirstName + ' ' + emp.LastName AS EmployeeName,
           emp.Email, DATEDIFF(DAY, GETDATE(), ec.ExpiryDate) AS DaysUntilExpiry
    FROM EmployeeCertifications ec
    INNER JOIN Employees emp ON ec.EmployeeId = emp.EmployeeId
    WHERE ec.Status = 'Active' AND ec.ExpiryDate <= DATEADD(DAY, @DaysAhead, GETDATE()) AND ec.ExpiryDate > GETDATE();
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetLowStockItems](@WarehouseId INT = NULL)
RETURNS TABLE
AS
RETURN
    SELECT sp.PartId, sp.PartNumber, sp.Name, sp.Category, sp.QuantityOnHand,
           sp.ReorderPoint, sp.ReorderQuantity, sp.UnitCost, sp.LeadTimeDays,
           sp.IsCritical, w.Name AS WarehouseName
    FROM SpareParts sp
    INNER JOIN Warehouses w ON sp.WarehouseId = w.WarehouseId
    WHERE sp.IsActive = 1 AND sp.QuantityOnHand <= sp.ReorderPoint
      AND (@WarehouseId IS NULL OR sp.WarehouseId = @WarehouseId);
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetOverdueMaintenanceOrders](@PlantId INT = NULL)
RETURNS TABLE
AS
RETURN
    SELECT m.OrderId, m.Description, m.Priority, m.Status, m.DueDate,
           DATEDIFF(DAY, m.DueDate, GETDATE()) AS DaysOverdue,
           e.Name AS EquipmentName, p.Name AS PlantName
    FROM MaintenanceOrders m
    INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
    INNER JOIN Plants p ON e.PlantId = p.PlantId
    WHERE m.Status NOT IN ('Completed', 'Cancelled') AND m.DueDate < GETDATE()
      AND (@PlantId IS NULL OR e.PlantId = @PlantId);
GO

PRINT 'Functions created (6 scalar + 3 table-valued = 9 functions).'
GO
