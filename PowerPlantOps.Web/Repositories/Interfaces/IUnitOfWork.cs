using System;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.Models.Compliance;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.Models.Training;
using PowerPlantOps.Web.Models.Assets;
using PowerPlantOps.Web.Models.Scheduling;
using PowerPlantOps.Web.Models.Financial;
using PowerPlantOps.Web.Models.Vendors;
using PowerPlantOps.Web.Models.Documents;
using PowerPlantOps.Web.Models.Communications;
using PowerPlantOps.Web.Models.QualityControl;
using PowerPlantOps.Web.Models.Analytics;

namespace PowerPlantOps.Web.Repositories.Interfaces
{
    /// <summary>
    /// Unit of Work interface that coordinates multiple repository operations
    /// within a single database transaction.
    /// </summary>
    public interface IUnitOfWork : IDisposable
    {
        // Core entities
        IRepository<Plant> Plants { get; }
        IRepository<Equipment> Equipment { get; }
        IRepository<MaintenanceOrder> MaintenanceOrders { get; }
        IRepository<GenerationLog> GenerationLogs { get; }
        IRepository<EmissionsRecord> EmissionsRecords { get; }
        IRepository<User> Users { get; }

        // Safety
        IRepository<Incident> Incidents { get; }
        IRepository<SafetyInspection> SafetyInspections { get; }
        IRepository<SafetyPermit> SafetyPermits { get; }
        IRepository<SafetyAction> SafetyActions { get; }
        IRepository<IncidentInvestigation> IncidentInvestigations { get; }

        // Workforce
        IRepository<Employee> Employees { get; }
        IRepository<Department> Departments { get; }
        IRepository<EmployeeShift> EmployeeShifts { get; }
        IRepository<TimeEntry> TimeEntries { get; }
        IRepository<LeaveRequest> LeaveRequests { get; }
        IRepository<EmployeeCertification> EmployeeCertifications { get; }

        // Inventory
        IRepository<SparePart> SpareParts { get; }
        IRepository<Warehouse> Warehouses { get; }
        IRepository<PurchaseOrder> PurchaseOrders { get; }
        IRepository<InventoryTransaction> InventoryTransactions { get; }

        // Fuel
        IRepository<FuelTank> FuelTanks { get; }
        IRepository<FuelDelivery> FuelDeliveries { get; }
        IRepository<FuelConsumption> FuelConsumptions { get; }
        IRepository<FuelContract> FuelContracts { get; }

        // Compliance
        IRepository<RegulatoryRequirement> RegulatoryRequirements { get; }
        IRepository<ComplianceAudit> ComplianceAudits { get; }

        // Environmental
        IRepository<EnvironmentalMonitor> EnvironmentalMonitors { get; }
        IRepository<WaterUsage> WaterUsages { get; }
        IRepository<WasteDisposal> WasteDisposals { get; }

        // Training
        IRepository<TrainingCourse> TrainingCourses { get; }
        IRepository<TrainingSession> TrainingSessions { get; }
        IRepository<TrainingRecord> TrainingRecords { get; }

        // Assets
        IRepository<Asset> Assets { get; }
        IRepository<AssetCategory> AssetCategories { get; }

        // Scheduling
        IRepository<PlantSchedule> PlantSchedules { get; }
        IRepository<ScheduleTask> ScheduleTasks { get; }

        // Financial
        IRepository<Budget> Budgets { get; }
        IRepository<Invoice> Invoices { get; }

        // Vendors
        IRepository<Vendor> Vendors { get; }
        IRepository<VendorPerformance> VendorPerformances { get; }

        // Documents
        IRepository<Document> Documents { get; }

        // Communications
        IRepository<Notification> Notifications { get; }
        IRepository<Announcement> Announcements { get; }

        // Quality Control
        IRepository<QualityInspection> QualityInspections { get; }

        // Analytics
        IRepository<PerformanceMetric> PerformanceMetrics { get; }
        IRepository<KPIDashboard> KPIDashboards { get; }

        /// <summary>
        /// Saves all changes made in this unit of work to the database.
        /// </summary>
        /// <returns>Number of state entries written to the database</returns>
        int Complete();
    }
}
