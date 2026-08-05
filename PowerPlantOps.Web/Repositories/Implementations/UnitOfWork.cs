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
using PowerPlantOps.Web.Repositories.Interfaces;

namespace PowerPlantOps.Web.Repositories.Implementations
{
    /// <summary>
    /// Unit of Work implementation that coordinates repository operations
    /// within a single database transaction using Entity Framework.
    /// </summary>
    public class UnitOfWork : IUnitOfWork
    {
        private readonly PowerPlantDbContext _context;
        private bool _disposed = false;

        // Core repositories
        private IRepository<Plant> _plants;
        private IRepository<Equipment> _equipment;
        private IRepository<MaintenanceOrder> _maintenanceOrders;
        private IRepository<GenerationLog> _generationLogs;
        private IRepository<EmissionsRecord> _emissionsRecords;
        private IRepository<User> _users;

        // Safety repositories
        private IRepository<Incident> _incidents;
        private IRepository<SafetyInspection> _safetyInspections;
        private IRepository<SafetyPermit> _safetyPermits;
        private IRepository<SafetyAction> _safetyActions;
        private IRepository<IncidentInvestigation> _incidentInvestigations;

        // Workforce repositories
        private IRepository<Employee> _employees;
        private IRepository<Department> _departments;
        private IRepository<EmployeeShift> _employeeShifts;
        private IRepository<TimeEntry> _timeEntries;
        private IRepository<LeaveRequest> _leaveRequests;
        private IRepository<EmployeeCertification> _employeeCertifications;

        // Inventory repositories
        private IRepository<SparePart> _spareParts;
        private IRepository<Warehouse> _warehouses;
        private IRepository<PurchaseOrder> _purchaseOrders;
        private IRepository<InventoryTransaction> _inventoryTransactions;

        // Fuel repositories
        private IRepository<FuelTank> _fuelTanks;
        private IRepository<FuelDelivery> _fuelDeliveries;
        private IRepository<FuelConsumption> _fuelConsumptions;
        private IRepository<FuelContract> _fuelContracts;

        // Compliance repositories
        private IRepository<RegulatoryRequirement> _regulatoryRequirements;
        private IRepository<ComplianceAudit> _complianceAudits;

        // Environmental repositories
        private IRepository<EnvironmentalMonitor> _environmentalMonitors;
        private IRepository<WaterUsage> _waterUsages;
        private IRepository<WasteDisposal> _wasteDisposals;

        // Training repositories
        private IRepository<TrainingCourse> _trainingCourses;
        private IRepository<TrainingSession> _trainingSessions;
        private IRepository<TrainingRecord> _trainingRecords;

        // Assets repositories
        private IRepository<Asset> _assets;
        private IRepository<AssetCategory> _assetCategories;

        // Scheduling repositories
        private IRepository<PlantSchedule> _plantSchedules;
        private IRepository<ScheduleTask> _scheduleTasks;

        // Financial repositories
        private IRepository<Budget> _budgets;
        private IRepository<Invoice> _invoices;

        // Vendors repositories
        private IRepository<Vendor> _vendors;
        private IRepository<VendorPerformance> _vendorPerformances;

        // Documents repositories
        private IRepository<Document> _documents;

        // Communications repositories
        private IRepository<Notification> _notifications;
        private IRepository<Announcement> _announcements;

        // Quality Control repositories
        private IRepository<QualityInspection> _qualityInspections;

        // Analytics repositories
        private IRepository<PerformanceMetric> _performanceMetrics;
        private IRepository<KPIDashboard> _kpiDashboards;

        /// <summary>
        /// Initializes a new UnitOfWork with a fresh database context.
        /// </summary>
        public UnitOfWork()
        {
            _context = new PowerPlantDbContext();
        }

        /// <summary>
        /// Initializes a new UnitOfWork with an existing database context.
        /// </summary>
        public UnitOfWork(PowerPlantDbContext context)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
        }

        // Core entity properties
        public IRepository<Plant> Plants => _plants ?? (_plants = new Repository<Plant>(_context));
        public IRepository<Equipment> Equipment => _equipment ?? (_equipment = new Repository<Equipment>(_context));
        public IRepository<MaintenanceOrder> MaintenanceOrders => _maintenanceOrders ?? (_maintenanceOrders = new Repository<MaintenanceOrder>(_context));
        public IRepository<GenerationLog> GenerationLogs => _generationLogs ?? (_generationLogs = new Repository<GenerationLog>(_context));
        public IRepository<EmissionsRecord> EmissionsRecords => _emissionsRecords ?? (_emissionsRecords = new Repository<EmissionsRecord>(_context));
        public IRepository<User> Users => _users ?? (_users = new Repository<User>(_context));

        // Safety properties
        public IRepository<Incident> Incidents => _incidents ?? (_incidents = new Repository<Incident>(_context));
        public IRepository<SafetyInspection> SafetyInspections => _safetyInspections ?? (_safetyInspections = new Repository<SafetyInspection>(_context));
        public IRepository<SafetyPermit> SafetyPermits => _safetyPermits ?? (_safetyPermits = new Repository<SafetyPermit>(_context));
        public IRepository<SafetyAction> SafetyActions => _safetyActions ?? (_safetyActions = new Repository<SafetyAction>(_context));
        public IRepository<IncidentInvestigation> IncidentInvestigations => _incidentInvestigations ?? (_incidentInvestigations = new Repository<IncidentInvestigation>(_context));

        // Workforce properties
        public IRepository<Employee> Employees => _employees ?? (_employees = new Repository<Employee>(_context));
        public IRepository<Department> Departments => _departments ?? (_departments = new Repository<Department>(_context));
        public IRepository<EmployeeShift> EmployeeShifts => _employeeShifts ?? (_employeeShifts = new Repository<EmployeeShift>(_context));
        public IRepository<TimeEntry> TimeEntries => _timeEntries ?? (_timeEntries = new Repository<TimeEntry>(_context));
        public IRepository<LeaveRequest> LeaveRequests => _leaveRequests ?? (_leaveRequests = new Repository<LeaveRequest>(_context));
        public IRepository<EmployeeCertification> EmployeeCertifications => _employeeCertifications ?? (_employeeCertifications = new Repository<EmployeeCertification>(_context));

        // Inventory properties
        public IRepository<SparePart> SpareParts => _spareParts ?? (_spareParts = new Repository<SparePart>(_context));
        public IRepository<Warehouse> Warehouses => _warehouses ?? (_warehouses = new Repository<Warehouse>(_context));
        public IRepository<PurchaseOrder> PurchaseOrders => _purchaseOrders ?? (_purchaseOrders = new Repository<PurchaseOrder>(_context));
        public IRepository<InventoryTransaction> InventoryTransactions => _inventoryTransactions ?? (_inventoryTransactions = new Repository<InventoryTransaction>(_context));

        // Fuel properties
        public IRepository<FuelTank> FuelTanks => _fuelTanks ?? (_fuelTanks = new Repository<FuelTank>(_context));
        public IRepository<FuelDelivery> FuelDeliveries => _fuelDeliveries ?? (_fuelDeliveries = new Repository<FuelDelivery>(_context));
        public IRepository<FuelConsumption> FuelConsumptions => _fuelConsumptions ?? (_fuelConsumptions = new Repository<FuelConsumption>(_context));
        public IRepository<FuelContract> FuelContracts => _fuelContracts ?? (_fuelContracts = new Repository<FuelContract>(_context));

        // Compliance properties
        public IRepository<RegulatoryRequirement> RegulatoryRequirements => _regulatoryRequirements ?? (_regulatoryRequirements = new Repository<RegulatoryRequirement>(_context));
        public IRepository<ComplianceAudit> ComplianceAudits => _complianceAudits ?? (_complianceAudits = new Repository<ComplianceAudit>(_context));

        // Environmental properties
        public IRepository<EnvironmentalMonitor> EnvironmentalMonitors => _environmentalMonitors ?? (_environmentalMonitors = new Repository<EnvironmentalMonitor>(_context));
        public IRepository<WaterUsage> WaterUsages => _waterUsages ?? (_waterUsages = new Repository<WaterUsage>(_context));
        public IRepository<WasteDisposal> WasteDisposals => _wasteDisposals ?? (_wasteDisposals = new Repository<WasteDisposal>(_context));

        // Training properties
        public IRepository<TrainingCourse> TrainingCourses => _trainingCourses ?? (_trainingCourses = new Repository<TrainingCourse>(_context));
        public IRepository<TrainingSession> TrainingSessions => _trainingSessions ?? (_trainingSessions = new Repository<TrainingSession>(_context));
        public IRepository<TrainingRecord> TrainingRecords => _trainingRecords ?? (_trainingRecords = new Repository<TrainingRecord>(_context));

        // Assets properties
        public IRepository<Asset> Assets => _assets ?? (_assets = new Repository<Asset>(_context));
        public IRepository<AssetCategory> AssetCategories => _assetCategories ?? (_assetCategories = new Repository<AssetCategory>(_context));

        // Scheduling properties
        public IRepository<PlantSchedule> PlantSchedules => _plantSchedules ?? (_plantSchedules = new Repository<PlantSchedule>(_context));
        public IRepository<ScheduleTask> ScheduleTasks => _scheduleTasks ?? (_scheduleTasks = new Repository<ScheduleTask>(_context));

        // Financial properties
        public IRepository<Budget> Budgets => _budgets ?? (_budgets = new Repository<Budget>(_context));
        public IRepository<Invoice> Invoices => _invoices ?? (_invoices = new Repository<Invoice>(_context));

        // Vendors properties
        public IRepository<Vendor> Vendors => _vendors ?? (_vendors = new Repository<Vendor>(_context));
        public IRepository<VendorPerformance> VendorPerformances => _vendorPerformances ?? (_vendorPerformances = new Repository<VendorPerformance>(_context));

        // Documents properties
        public IRepository<Document> Documents => _documents ?? (_documents = new Repository<Document>(_context));

        // Communications properties
        public IRepository<Notification> Notifications => _notifications ?? (_notifications = new Repository<Notification>(_context));
        public IRepository<Announcement> Announcements => _announcements ?? (_announcements = new Repository<Announcement>(_context));

        // Quality Control properties
        public IRepository<QualityInspection> QualityInspections => _qualityInspections ?? (_qualityInspections = new Repository<QualityInspection>(_context));

        // Analytics properties
        public IRepository<PerformanceMetric> PerformanceMetrics => _performanceMetrics ?? (_performanceMetrics = new Repository<PerformanceMetric>(_context));
        public IRepository<KPIDashboard> KPIDashboards => _kpiDashboards ?? (_kpiDashboards = new Repository<KPIDashboard>(_context));

        /// <inheritdoc/>
        public int Complete()
        {
            return _context.SaveChanges();
        }

        /// <summary>
        /// Disposes the database context and releases all resources.
        /// </summary>
        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }

        protected virtual void Dispose(bool disposing)
        {
            if (!_disposed)
            {
                if (disposing)
                {
                    _context.Dispose();
                }
                _disposed = true;
            }
        }
    }
}
