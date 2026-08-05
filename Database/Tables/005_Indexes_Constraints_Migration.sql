-- ============================================================
-- Database Migration Scripts
-- Power Plant Operations Management System
-- Version: 2.0.0 - Module Expansion
-- ============================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================
-- MIGRATION: Add comprehensive indexes for performance
-- ============================================================
PRINT 'Creating performance indexes...'
GO

-- Safety module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Incidents_PlantId_Status') CREATE NONCLUSTERED INDEX [IX_Incidents_PlantId_Status] ON [dbo].[Incidents]([PlantId], [Status]) INCLUDE ([Title], [Severity], [IncidentDate], [Category])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Incidents_ReportedBy') CREATE NONCLUSTERED INDEX [IX_Incidents_ReportedBy] ON [dbo].[Incidents]([ReportedByUserId]) INCLUDE ([Title], [Status], [IncidentDate])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Incidents_Category') CREATE NONCLUSTERED INDEX [IX_Incidents_Category] ON [dbo].[Incidents]([Category], [PlantId]) INCLUDE ([Title], [Severity], [Status])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_SafetyInspections_PlantId_Status') CREATE NONCLUSTERED INDEX [IX_SafetyInspections_PlantId_Status] ON [dbo].[SafetyInspections]([PlantId], [Status]) INCLUDE ([Title], [ScheduledDate], [InspectorId])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_SafetyPermits_Status_ExpiryDate') CREATE NONCLUSTERED INDEX [IX_SafetyPermits_Status_ExpiryDate] ON [dbo].[SafetyPermits]([Status], [ExpiryDate]) INCLUDE ([PermitNumber], [PermitType], [PlantId])
GO

-- Workforce module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Employees_PlantId_Status') CREATE NONCLUSTERED INDEX [IX_Employees_PlantId_Status] ON [dbo].[Employees]([PlantId], [Status]) INCLUDE ([FirstName], [LastName], [JobTitle], [DepartmentId])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_TimeEntries_EmployeeId_Date') CREATE NONCLUSTERED INDEX [IX_TimeEntries_EmployeeId_Date] ON [dbo].[TimeEntries]([EmployeeId], [EntryDate]) INCLUDE ([HoursWorked], [OvertimeHours], [Status])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_LeaveRequests_EmployeeId_Status') CREATE NONCLUSTERED INDEX [IX_LeaveRequests_EmployeeId_Status] ON [dbo].[LeaveRequests]([EmployeeId], [Status]) INCLUDE ([StartDate], [EndDate], [TotalDays])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_EmployeeCertifications_ExpiryDate') CREATE NONCLUSTERED INDEX [IX_EmployeeCertifications_ExpiryDate] ON [dbo].[EmployeeCertifications]([ExpiryDate]) WHERE [Status] = 'Active'
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_EmployeeShifts_Date_Plant') CREATE NONCLUSTERED INDEX [IX_EmployeeShifts_Date_Plant] ON [dbo].[EmployeeShifts]([ShiftDate], [PlantId]) INCLUDE ([EmployeeId], [ShiftType], [Status])
GO

-- Inventory module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_SpareParts_Category_Active') CREATE NONCLUSTERED INDEX [IX_SpareParts_Category_Active] ON [dbo].[SpareParts]([Category], [IsActive]) INCLUDE ([Name], [QuantityOnHand], [ReorderPoint], [UnitCost])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_SpareParts_BelowReorder') CREATE NONCLUSTERED INDEX [IX_SpareParts_BelowReorder] ON [dbo].[SpareParts]([WarehouseId]) WHERE [QuantityOnHand] <= [ReorderPoint] AND [IsActive] = 1
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_InventoryTransactions_Date') CREATE NONCLUSTERED INDEX [IX_InventoryTransactions_Date] ON [dbo].[InventoryTransactions]([TransactionDate] DESC) INCLUDE ([PartId], [TransactionType], [Quantity])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_PurchaseOrders_VendorId_Status') CREATE NONCLUSTERED INDEX [IX_PurchaseOrders_VendorId_Status] ON [dbo].[PurchaseOrders]([VendorId], [Status]) INCLUDE ([PONumber], [TotalAmount], [OrderDate])
GO

-- Fuel module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_FuelConsumptions_PlantId_Date') CREATE NONCLUSTERED INDEX [IX_FuelConsumptions_PlantId_Date] ON [dbo].[FuelConsumptions]([PlantId], [ConsumptionDate]) INCLUDE ([TankId], [QuantityConsumed], [Cost])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_FuelDeliveries_ContractId_Date') CREATE NONCLUSTERED INDEX [IX_FuelDeliveries_ContractId_Date] ON [dbo].[FuelDeliveries]([FuelContractId], [DeliveryDate]) INCLUDE ([QuantityDelivered], [TotalCost], [Status])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_FuelTanks_PlantId_Status') CREATE NONCLUSTERED INDEX [IX_FuelTanks_PlantId_Status] ON [dbo].[FuelTanks]([PlantId], [Status]) INCLUDE ([Name], [FuelType], [CurrentLevel], [MinimumLevel])
GO

-- Compliance module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_ComplianceAudits_PlantId_Status') CREATE NONCLUSTERED INDEX [IX_ComplianceAudits_PlantId_Status] ON [dbo].[ComplianceAudits]([PlantId], [Status]) INCLUDE ([Title], [PlannedDate], [OverallRating])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditFindings_AuditId_Severity') CREATE NONCLUSTERED INDEX [IX_AuditFindings_AuditId_Severity] ON [dbo].[AuditFindings]([AuditId], [Severity]) INCLUDE ([Title], [Status], [DueDate])
GO

-- Environmental module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_EnvironmentalReadings_AboveLimit') CREATE NONCLUSTERED INDEX [IX_EnvironmentalReadings_AboveLimit] ON [dbo].[EnvironmentalReadings]([MonitorId], [Timestamp] DESC) WHERE [IsAboveLimit] = 1
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_WaterUsage_PlantId_Date') CREATE NONCLUSTERED INDEX [IX_WaterUsage_PlantId_Date] ON [dbo].[WaterUsage]([PlantId], [UsageDate]) INCLUDE ([WaterSource], [Volume], [Cost])
GO

-- Financial module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Invoices_VendorId_Status') CREATE NONCLUSTERED INDEX [IX_Invoices_VendorId_Status] ON [dbo].[Invoices]([VendorId], [Status]) INCLUDE ([InvoiceNumber], [TotalAmount], [DueDate])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Budgets_PlantId_Year') CREATE NONCLUSTERED INDEX [IX_Budgets_PlantId_Year] ON [dbo].[Budgets]([PlantId], [FiscalYear]) INCLUDE ([Name], [TotalBudgetAmount], [SpentAmount], [Status])
GO

-- Training module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_TrainingRecords_EmployeeId_Status') CREATE NONCLUSTERED INDEX [IX_TrainingRecords_EmployeeId_Status] ON [dbo].[TrainingRecords]([EmployeeId], [Status]) INCLUDE ([CourseId], [CompletionDate], [Score])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_TrainingSessions_PlantId_Date') CREATE NONCLUSTERED INDEX [IX_TrainingSessions_PlantId_Date] ON [dbo].[TrainingSessions]([PlantId], [StartDate]) INCLUDE ([CourseId], [Status], [EnrolledCount])
GO

-- Vendor module indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Vendors_Category_Status') CREATE NONCLUSTERED INDEX [IX_Vendors_Category_Status] ON [dbo].[Vendors]([Category], [Status]) INCLUDE ([CompanyName], [IsPreferred], [Rating])
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_VendorPerformances_VendorId_Date') CREATE NONCLUSTERED INDEX [IX_VendorPerformances_VendorId_Date] ON [dbo].[VendorPerformances]([VendorId], [EvaluationDate] DESC) INCLUDE ([OverallScore], [Rating])
GO

-- Notification indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Notifications_Recipient_Unread') CREATE NONCLUSTERED INDEX [IX_Notifications_Recipient_Unread] ON [dbo].[Notifications]([RecipientUserId], [IsRead]) INCLUDE ([Title], [CreatedDate], [Priority]) WHERE [IsRead] = 0
GO

-- Performance Metrics indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_PerformanceMetrics_Code_Date') CREATE NONCLUSTERED INDEX [IX_PerformanceMetrics_Code_Date] ON [dbo].[PerformanceMetrics]([MetricCode], [MeasurementDate] DESC) INCLUDE ([Value], [TargetValue], [Status])
GO

-- Audit Log indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_UserId_Date') CREATE NONCLUSTERED INDEX [IX_AuditLog_UserId_Date] ON [dbo].[AuditLog]([UserId], [ActionDate] DESC) INCLUDE ([TableName], [Action], [Details])
GO

PRINT 'All performance indexes created successfully.'
GO

-- ============================================================
-- MIGRATION: Add computed columns and constraints
-- ============================================================
PRINT 'Adding computed columns and check constraints...'
GO

-- Add check constraints
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_Incidents_Severity')
    ALTER TABLE [dbo].[Incidents] ADD CONSTRAINT [CK_Incidents_Severity] CHECK ([Severity] IN ('Low','Medium','High','Critical'))
GO
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_Employees_Status')
    ALTER TABLE [dbo].[Employees] ADD CONSTRAINT [CK_Employees_Status] CHECK ([Status] IN ('Active','Inactive','On Leave','Terminated','Suspended'))
GO
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_SpareParts_QuantityOnHand')
    ALTER TABLE [dbo].[SpareParts] ADD CONSTRAINT [CK_SpareParts_QuantityOnHand] CHECK ([QuantityOnHand] >= 0)
GO
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_FuelTanks_CurrentLevel')
    ALTER TABLE [dbo].[FuelTanks] ADD CONSTRAINT [CK_FuelTanks_CurrentLevel] CHECK ([CurrentLevel] >= 0 AND [CurrentLevel] <= [TotalCapacity])
GO
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_Budgets_FiscalYear')
    ALTER TABLE [dbo].[Budgets] ADD CONSTRAINT [CK_Budgets_FiscalYear] CHECK ([FiscalYear] >= 2000 AND [FiscalYear] <= 2100)
GO
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'CK_TrainingRecords_Score')
    ALTER TABLE [dbo].[TrainingRecords] ADD CONSTRAINT [CK_TrainingRecords_Score] CHECK ([Score] IS NULL OR ([Score] >= 0 AND [Score] <= 100))
GO

PRINT 'Computed columns and constraints added successfully.'
GO
