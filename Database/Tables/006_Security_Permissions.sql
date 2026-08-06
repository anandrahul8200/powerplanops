-- ============================================================
-- Security: Grant Execute Permissions on All Stored Procedures
-- Database Roles and Permissions Configuration
-- ============================================================
SET ANSI_NULLS ON
GO

-- Create database roles
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'PowerPlantOps_Reader')
    CREATE ROLE [PowerPlantOps_Reader]
GO
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'PowerPlantOps_Writer')
    CREATE ROLE [PowerPlantOps_Writer]
GO
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'PowerPlantOps_Admin')
    CREATE ROLE [PowerPlantOps_Admin]
GO
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'PowerPlantOps_Reporter')
    CREATE ROLE [PowerPlantOps_Reporter]
GO

-- Grant SELECT on all tables to Reader role
GRANT SELECT ON [dbo].[Plants] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Plants] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Plants] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Equipment] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Equipment] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Equipment] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[MaintenanceOrders] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[MaintenanceOrders] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[MaintenanceOrders] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[GenerationLogs] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[GenerationLogs] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[GenerationLogs] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[EmissionsRecords] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[EmissionsRecords] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[EmissionsRecords] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Users] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Users] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Users] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Incidents] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Incidents] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Incidents] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[IncidentWitnesses] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[IncidentWitnesses] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[IncidentWitnesses] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[IncidentAttachments] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[IncidentAttachments] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[IncidentAttachments] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[SafetyInspections] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[SafetyInspections] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[SafetyInspections] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[SafetyInspectionItems] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[SafetyInspectionItems] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[SafetyInspectionItems] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[SafetyPermits] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[SafetyPermits] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[SafetyPermits] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[PermitIsolations] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[PermitIsolations] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[PermitIsolations] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[IncidentInvestigations] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[IncidentInvestigations] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[IncidentInvestigations] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[InvestigationTeamMembers] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[InvestigationTeamMembers] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[InvestigationTeamMembers] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[SafetyActions] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[SafetyActions] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[SafetyActions] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Departments] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Departments] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Departments] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Employees] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Employees] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Employees] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[EmployeeCertifications] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[EmployeeCertifications] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[EmployeeCertifications] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[EmployeeShifts] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[EmployeeShifts] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[EmployeeShifts] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[TimeEntries] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[TimeEntries] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[TimeEntries] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[LeaveRequests] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[LeaveRequests] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[LeaveRequests] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Warehouses] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Warehouses] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Warehouses] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[SpareParts] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[SpareParts] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[SpareParts] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[PurchaseOrders] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[PurchaseOrders] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[PurchaseOrders] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[PurchaseOrderItems] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[PurchaseOrderItems] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[PurchaseOrderItems] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[InventoryTransactions] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[InventoryTransactions] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[InventoryTransactions] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[StockAdjustments] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[StockAdjustments] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[StockAdjustments] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[FuelTanks] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[FuelTanks] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[FuelTanks] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[FuelContracts] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[FuelContracts] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[FuelContracts] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[FuelDeliveries] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[FuelDeliveries] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[FuelDeliveries] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[FuelConsumptions] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[FuelConsumptions] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[FuelConsumptions] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[FuelQualityTests] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[FuelQualityTests] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[FuelQualityTests] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[RegulatoryRequirements] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[RegulatoryRequirements] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[RegulatoryRequirements] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[ComplianceAudits] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[ComplianceAudits] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[ComplianceAudits] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[AuditFindings] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[AuditFindings] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[AuditFindings] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[ComplianceDocuments] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[ComplianceDocuments] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[ComplianceDocuments] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[EnvironmentalMonitors] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[EnvironmentalMonitors] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[EnvironmentalMonitors] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[EnvironmentalReadings] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[EnvironmentalReadings] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[EnvironmentalReadings] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[WaterUsage] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[WaterUsage] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[WaterUsage] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[WasteDisposals] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[WasteDisposals] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[WasteDisposals] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[TrainingCourses] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[TrainingCourses] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[TrainingCourses] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[TrainingSessions] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[TrainingSessions] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[TrainingSessions] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[TrainingRecords] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[TrainingRecords] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[TrainingRecords] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[AssetCategories] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[AssetCategories] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[AssetCategories] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Assets] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Assets] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Assets] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[AssetMaintenanceHistory] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[AssetMaintenanceHistory] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[AssetMaintenanceHistory] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[PlantSchedules] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[PlantSchedules] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[PlantSchedules] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[ScheduleTasks] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[ScheduleTasks] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[ScheduleTasks] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Budgets] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Budgets] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Budgets] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[BudgetLineItems] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[BudgetLineItems] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[BudgetLineItems] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Invoices] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Invoices] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Invoices] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[InvoiceLineItems] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[InvoiceLineItems] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[InvoiceLineItems] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Vendors] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Vendors] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Vendors] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[VendorContacts] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[VendorContacts] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[VendorContacts] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[VendorPerformances] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[VendorPerformances] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[VendorPerformances] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Documents] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Documents] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Documents] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[DocumentRevisions] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[DocumentRevisions] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[DocumentRevisions] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Notifications] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Notifications] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Notifications] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[Announcements] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[Announcements] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[Announcements] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[QualityInspections] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[QualityInspections] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[QualityInspections] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[QualityTestResults] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[QualityTestResults] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[QualityTestResults] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[KPIDashboards] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[KPIDashboards] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[KPIDashboards] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[KPIWidgets] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[KPIWidgets] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[KPIWidgets] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[PerformanceMetrics] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[PerformanceMetrics] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[PerformanceMetrics] TO [PowerPlantOps_Admin]
GO
GRANT SELECT ON [dbo].[AuditLog] TO [PowerPlantOps_Reader]
GO
GRANT SELECT, INSERT, UPDATE ON [dbo].[AuditLog] TO [PowerPlantOps_Writer]
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON [dbo].[AuditLog] TO [PowerPlantOps_Admin]
GO

-- Grant EXECUTE on stored procedures
IF OBJECT_ID('[dbo].[sp_Incident_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Incident_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Incident_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyInspection_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyInspection_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyPermit_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyPermit_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SafetyAction_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SafetyAction_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Employee_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Employee_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Department_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Department_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_EmployeeShift_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_EmployeeShift_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TimeEntry_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TimeEntry_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_LeaveRequest_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_LeaveRequest_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_SparePart_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_SparePart_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Warehouse_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Warehouse_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PurchaseOrder_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PurchaseOrder_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelTank_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelTank_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelDelivery_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelDelivery_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelConsumption_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelConsumption_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_FuelContract_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_FuelContract_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_RegulatoryRequirement_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_RegulatoryRequirement_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_ComplianceAudit_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_ComplianceAudit_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_TrainingCourse_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_TrainingCourse_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Asset_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Asset_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Budget_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Budget_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Invoice_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Invoice_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Vendor_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Vendor_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Document_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Document_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_Notification_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_Notification_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_QualityInspection_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_QualityInspection_GetSummary] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_GetAll]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_GetAll] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_GetById]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_GetById] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_Insert]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_Insert] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_Update]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_Update] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_Delete]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_Delete] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_Search]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_Search] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_GetCount]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_GetCount] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_GetByDateRange]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_GetByDateRange] TO [PowerPlantOps_Writer]
GO
IF OBJECT_ID('[dbo].[sp_PerformanceMetric_GetSummary]') IS NOT NULL GRANT EXECUTE ON [dbo].[sp_PerformanceMetric_GetSummary] TO [PowerPlantOps_Writer]
GO

PRINT 'All permissions granted successfully.'
GO
