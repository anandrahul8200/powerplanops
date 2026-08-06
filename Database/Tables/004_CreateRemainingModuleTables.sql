-- ============================================================
-- Compliance, Environmental, Training, Assets, Scheduling,
-- Financial, Vendors, Documents, Communications, QualityControl,
-- Analytics Module Tables
-- Power Plant Operations Management System  
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Regulatory Requirements
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[RegulatoryRequirements]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[RegulatoryRequirements]([RequirementId] INT IDENTITY(1,1) NOT NULL,[RequirementCode] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(4000) NOT NULL,[RegulatoryBody] NVARCHAR(100) NOT NULL,[Category] NVARCHAR(100) NOT NULL,[Jurisdiction] NVARCHAR(50) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Active'',[EffectiveDate] DATE NOT NULL,[ReviewDate] DATE NULL,[ComplianceDueDate] DATE NULL,[Frequency] NVARCHAR(50) NULL,[RiskLevel] NVARCHAR(50) NULL,[PenaltyAmount] DECIMAL(18,2) NULL,[ComplianceActions] NVARCHAR(2000) NULL,[ResponsibleUserId] INT NULL,[ApplicableToAllPlants] BIT NOT NULL DEFAULT 0,[PlantId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_RegulatoryRequirements] PRIMARY KEY CLUSTERED ([RequirementId] ASC))
END
GO

-- Compliance Audits
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[ComplianceAudits]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[ComplianceAudits]([AuditId] INT IDENTITY(1,1) NOT NULL,[AuditNumber] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[AuditType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Planned'',[RequirementId] INT NULL,[PlantId] INT NOT NULL,[PlannedDate] DATE NOT NULL,[StartDate] DATE NULL,[EndDate] DATE NULL,[LeadAuditorId] INT NOT NULL,[AuditFirm] NVARCHAR(100) NULL,[Scope] NVARCHAR(50) NULL,[OverallRating] NVARCHAR(50) NULL,[FindingsCount] INT NOT NULL DEFAULT 0,[CriticalFindings] INT NOT NULL DEFAULT 0,[MajorFindings] INT NOT NULL DEFAULT 0,[MinorFindings] INT NOT NULL DEFAULT 0,[Summary] NVARCHAR(4000) NULL,[Recommendations] NVARCHAR(4000) NULL,[FollowUpDate] DATE NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_ComplianceAudits] PRIMARY KEY CLUSTERED ([AuditId] ASC),CONSTRAINT [FK_ComplianceAudits_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Audit Findings
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[AuditFindings]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[AuditFindings]([FindingId] INT IDENTITY(1,1) NOT NULL,[AuditId] INT NOT NULL,[Title] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(4000) NOT NULL,[Severity] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Open'',[Area] NVARCHAR(100) NULL,[CorrectiveAction] NVARCHAR(2000) NULL,[DueDate] DATE NULL,[ClosureDate] DATE NULL,[AssignedToUserId] INT NULL,[VerifiedByUserId] INT NULL,[Evidence] NVARCHAR(1000) NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_AuditFindings] PRIMARY KEY CLUSTERED ([FindingId] ASC),CONSTRAINT [FK_AuditFindings_Audits] FOREIGN KEY([AuditId]) REFERENCES [dbo].[ComplianceAudits]([AuditId]))
END
GO

-- Environmental Monitors
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[EnvironmentalMonitors]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[EnvironmentalMonitors]([MonitorId] INT IDENTITY(1,1) NOT NULL,[MonitorCode] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[MonitorType] NVARCHAR(50) NOT NULL,[ParameterMeasured] NVARCHAR(100) NOT NULL,[UnitOfMeasure] NVARCHAR(30) NULL,[Location] NVARCHAR(100) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Active'',[RegulatoryLimit] DECIMAL(18,4) NULL,[WarningThreshold] DECIMAL(18,4) NULL,[CriticalThreshold] DECIMAL(18,4) NULL,[CurrentReading] DECIMAL(18,4) NULL,[LastReadingDate] DATETIME NULL,[ReadingFrequencyMinutes] INT NOT NULL DEFAULT 15,[InstallationDate] DATE NULL,[LastCalibrationDate] DATE NULL,[NextCalibrationDate] DATE NULL,[Manufacturer] NVARCHAR(100) NULL,[Model] NVARCHAR(50) NULL,[SerialNumber] NVARCHAR(50) NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_EnvironmentalMonitors] PRIMARY KEY CLUSTERED ([MonitorId] ASC),CONSTRAINT [FK_EnvironmentalMonitors_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Environmental Readings
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[EnvironmentalReadings]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[EnvironmentalReadings]([ReadingId] BIGINT IDENTITY(1,1) NOT NULL,[MonitorId] INT NOT NULL,[Value] DECIMAL(18,4) NOT NULL,[Timestamp] DATETIME NOT NULL,[QualityStatus] NVARCHAR(50) NULL,[IsAboveLimit] BIT NOT NULL DEFAULT 0,[IsAboveWarning] BIT NOT NULL DEFAULT 0,[Notes] NVARCHAR(500) NULL,[Temperature] DECIMAL(8,2) NULL,[Humidity] DECIMAL(5,2) NULL,[WindSpeed] DECIMAL(8,2) NULL,[WindDirection] NVARCHAR(50) NULL,CONSTRAINT [PK_EnvironmentalReadings] PRIMARY KEY CLUSTERED ([ReadingId] ASC),CONSTRAINT [FK_EnvironmentalReadings_Monitors] FOREIGN KEY([MonitorId]) REFERENCES [dbo].[EnvironmentalMonitors]([MonitorId]))
END
GO

CREATE NONCLUSTERED INDEX [IX_EnvironmentalReadings_MonitorId_Timestamp] ON [dbo].[EnvironmentalReadings]([MonitorId],[Timestamp] DESC)
GO

-- Water Usage
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[WaterUsage]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[WaterUsage]([UsageId] INT IDENTITY(1,1) NOT NULL,[PlantId] INT NOT NULL,[UsageDate] DATE NOT NULL,[WaterSource] NVARCHAR(50) NOT NULL,[UsageType] NVARCHAR(50) NOT NULL,[Volume] DECIMAL(18,2) NOT NULL,[Cost] DECIMAL(18,2) NULL,[TemperatureIn] DECIMAL(5,2) NULL,[TemperatureOut] DECIMAL(5,2) NULL,[PHLevel] DECIMAL(4,2) NULL,[DischargeVolume] DECIMAL(18,2) NULL,[DischargeQuality] NVARCHAR(50) NULL,[Notes] NVARCHAR(500) NULL,[RecordedByUserId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_WaterUsage] PRIMARY KEY CLUSTERED ([UsageId] ASC),CONSTRAINT [FK_WaterUsage_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Waste Disposals
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[WasteDisposals]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[WasteDisposals]([DisposalId] INT IDENTITY(1,1) NOT NULL,[DisposalNumber] NVARCHAR(50) NOT NULL,[WasteType] NVARCHAR(100) NOT NULL,[WasteClassification] NVARCHAR(50) NOT NULL,[Quantity] DECIMAL(18,2) NOT NULL,[UnitOfMeasure] NVARCHAR(30) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Pending'',[DisposalMethod] NVARCHAR(100) NOT NULL,[DisposalFacility] NVARCHAR(200) NULL,[Transporter] NVARCHAR(100) NULL,[ManifestNumber] NVARCHAR(50) NULL,[CollectionDate] DATE NULL,[DisposalDate] DATE NULL,[Cost] DECIMAL(18,2) NULL,[IsHazardous] BIT NOT NULL DEFAULT 0,[SpecialHandling] NVARCHAR(2000) NULL,[ApprovedByUserId] INT NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_WasteDisposals] PRIMARY KEY CLUSTERED ([DisposalId] ASC),CONSTRAINT [FK_WasteDisposals_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Training Courses
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[TrainingCourses]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[TrainingCourses]([CourseId] INT IDENTITY(1,1) NOT NULL,[CourseCode] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(4000) NOT NULL,[Category] NVARCHAR(100) NOT NULL,[Level] NVARCHAR(50) NULL,[DurationHours] DECIMAL(5,1) NOT NULL,[MaxParticipants] INT NOT NULL DEFAULT 20,[DeliveryMethod] NVARCHAR(50) NULL,[Provider] NVARCHAR(200) NULL,[CostPerPerson] DECIMAL(10,2) NULL,[IsMandatory] BIT NOT NULL DEFAULT 0,[RecertificationRequired] BIT NOT NULL DEFAULT 0,[RecertificationMonths] INT NULL,[Prerequisites] NVARCHAR(2000) NULL,[LearningObjectives] NVARCHAR(2000) NULL,[PassingScore] DECIMAL(5,2) NULL,[IsActive] BIT NOT NULL DEFAULT 1,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_TrainingCourses] PRIMARY KEY CLUSTERED ([CourseId] ASC))
END
GO

-- Training Sessions
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[TrainingSessions]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[TrainingSessions]([SessionId] INT IDENTITY(1,1) NOT NULL,[CourseId] INT NOT NULL,[SessionCode] NVARCHAR(50) NOT NULL,[StartDate] DATETIME NOT NULL,[EndDate] DATETIME NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Scheduled'',[Location] NVARCHAR(200) NULL,[Instructor] NVARCHAR(100) NULL,[InstructorId] INT NULL,[MaxCapacity] INT NOT NULL DEFAULT 20,[EnrolledCount] INT NOT NULL DEFAULT 0,[CompletedCount] INT NOT NULL DEFAULT 0,[Notes] NVARCHAR(1000) NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_TrainingSessions] PRIMARY KEY CLUSTERED ([SessionId] ASC),CONSTRAINT [FK_TrainingSessions_Courses] FOREIGN KEY([CourseId]) REFERENCES [dbo].[TrainingCourses]([CourseId]),CONSTRAINT [FK_TrainingSessions_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Training Records
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[TrainingRecords]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[TrainingRecords]([RecordId] INT IDENTITY(1,1) NOT NULL,[EmployeeId] INT NOT NULL,[CourseId] INT NOT NULL,[SessionId] INT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Enrolled'',[EnrollmentDate] DATE NOT NULL,[CompletionDate] DATE NULL,[Score] DECIMAL(5,2) NULL,[Passed] BIT NULL,[CertificateNumber] NVARCHAR(50) NULL,[CertificateExpiry] DATE NULL,[HoursCompleted] DECIMAL(5,1) NOT NULL DEFAULT 0,[Feedback] NVARCHAR(1000) NULL,[Rating] INT NULL,[Notes] NVARCHAR(500) NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_TrainingRecords] PRIMARY KEY CLUSTERED ([RecordId] ASC),CONSTRAINT [FK_TrainingRecords_Employees] FOREIGN KEY([EmployeeId]) REFERENCES [dbo].[Employees]([EmployeeId]),CONSTRAINT [FK_TrainingRecords_Courses] FOREIGN KEY([CourseId]) REFERENCES [dbo].[TrainingCourses]([CourseId]))
END
GO

-- Assets
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[AssetCategories]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[AssetCategories]([CategoryId] INT IDENTITY(1,1) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[Code] NVARCHAR(20) NULL,[Description] NVARCHAR(500) NULL,[ParentCategoryId] INT NULL,[DefaultDepreciationMethod] NVARCHAR(50) NULL,[DefaultUsefulLifeYears] INT NULL,[IsActive] BIT NOT NULL DEFAULT 1,[SortOrder] INT NOT NULL DEFAULT 0,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_AssetCategories] PRIMARY KEY CLUSTERED ([CategoryId] ASC))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[Assets]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[Assets]([AssetId] INT IDENTITY(1,1) NOT NULL,[AssetNumber] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(2000) NULL,[CategoryId] INT NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Active'',[Condition] NVARCHAR(50) NOT NULL DEFAULT ''Good'',[PurchaseDate] DATE NULL,[InstallationDate] DATE NULL,[CommissioningDate] DATE NULL,[DecommissioningDate] DATE NULL,[OriginalCost] DECIMAL(18,2) NULL,[CurrentBookValue] DECIMAL(18,2) NULL,[SalvageValue] DECIMAL(18,2) NULL,[ReplacementCost] DECIMAL(18,2) NULL,[DepreciationMethod] NVARCHAR(50) NULL,[UsefulLifeYears] INT NULL,[Manufacturer] NVARCHAR(100) NULL,[Model] NVARCHAR(100) NULL,[SerialNumber] NVARCHAR(100) NULL,[Location] NVARCHAR(100) NULL,[Barcode] NVARCHAR(50) NULL,[WarrantyExpiry] DATE NULL,[LastMaintenanceDate] DATE NULL,[NextMaintenanceDate] DATE NULL,[RunningHours] DECIMAL(10,2) NULL,[Criticality] NVARCHAR(50) NULL,[InsurancePolicy] NVARCHAR(100) NULL,[PlantId] INT NOT NULL,[EquipmentId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),[ModifiedDate] DATETIME NULL,CONSTRAINT [PK_Assets] PRIMARY KEY CLUSTERED ([AssetId] ASC),CONSTRAINT [FK_Assets_Categories] FOREIGN KEY([CategoryId]) REFERENCES [dbo].[AssetCategories]([CategoryId]),CONSTRAINT [FK_Assets_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Schedules
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[PlantSchedules]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[PlantSchedules]([ScheduleId] INT IDENTITY(1,1) NOT NULL,[ScheduleNumber] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[ScheduleType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Draft'',[PlantId] INT NOT NULL,[StartDate] DATETIME NOT NULL,[EndDate] DATETIME NOT NULL,[TargetOutputMW] DECIMAL(10,2) NULL,[PlannedDowntimeHours] DECIMAL(8,2) NOT NULL DEFAULT 0,[Priority] NVARCHAR(50) NULL,[Description] NVARCHAR(2000) NULL,[Constraints] NVARCHAR(1000) NULL,[CreatedByUserId] INT NOT NULL,[ApprovedByUserId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_PlantSchedules] PRIMARY KEY CLUSTERED ([ScheduleId] ASC),CONSTRAINT [FK_PlantSchedules_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[ScheduleTasks]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[ScheduleTasks]([TaskId] INT IDENTITY(1,1) NOT NULL,[ScheduleId] INT NOT NULL,[TaskName] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(2000) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Pending'',[Priority] NVARCHAR(50) NOT NULL DEFAULT ''Medium'',[PlannedStart] DATETIME NOT NULL,[PlannedEnd] DATETIME NOT NULL,[ActualStart] DATETIME NULL,[ActualEnd] DATETIME NULL,[DurationHours] DECIMAL(8,2) NOT NULL DEFAULT 0,[AssignedToUserId] INT NULL,[ProgressPercent] INT NOT NULL DEFAULT 0,[PredecessorTaskId] INT NULL,[EstimatedCost] DECIMAL(18,2) NULL,[ActualCost] DECIMAL(18,2) NULL,[Notes] NVARCHAR(500) NULL,[EquipmentId] INT NULL,CONSTRAINT [PK_ScheduleTasks] PRIMARY KEY CLUSTERED ([TaskId] ASC),CONSTRAINT [FK_ScheduleTasks_Schedules] FOREIGN KEY([ScheduleId]) REFERENCES [dbo].[PlantSchedules]([ScheduleId]))
END
GO

-- Budgets
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[Budgets]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[Budgets]([BudgetId] INT IDENTITY(1,1) NOT NULL,[BudgetCode] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(200) NOT NULL,[BudgetType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Draft'',[FiscalYear] INT NOT NULL,[StartDate] DATE NOT NULL,[EndDate] DATE NOT NULL,[TotalBudgetAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[AllocatedAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[SpentAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[RemainingAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[VariancePercent] DECIMAL(5,2) NOT NULL DEFAULT 0,[PlantId] INT NOT NULL,[DepartmentId] INT NULL,[ApprovedByUserId] INT NULL,[Notes] NVARCHAR(2000) NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_Budgets] PRIMARY KEY CLUSTERED ([BudgetId] ASC),CONSTRAINT [FK_Budgets_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[BudgetLineItems]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[BudgetLineItems]([LineItemId] INT IDENTITY(1,1) NOT NULL,[BudgetId] INT NOT NULL,[Description] NVARCHAR(200) NOT NULL,[Category] NVARCHAR(50) NOT NULL,[BudgetedAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[ActualAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[Variance] DECIMAL(18,2) NOT NULL DEFAULT 0,[GLAccount] NVARCHAR(50) NULL,[CostCenter] NVARCHAR(50) NULL,[Notes] NVARCHAR(500) NULL,CONSTRAINT [PK_BudgetLineItems] PRIMARY KEY CLUSTERED ([LineItemId] ASC),CONSTRAINT [FK_BudgetLineItems_Budgets] FOREIGN KEY([BudgetId]) REFERENCES [dbo].[Budgets]([BudgetId]))
END
GO

-- Invoices
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[Invoices]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[Invoices]([InvoiceId] INT IDENTITY(1,1) NOT NULL,[InvoiceNumber] NVARCHAR(50) NOT NULL,[InvoiceType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Pending'',[VendorId] INT NULL,[PurchaseOrderId] INT NULL,[InvoiceDate] DATE NOT NULL,[DueDate] DATE NOT NULL,[PaymentDate] DATE NULL,[Subtotal] DECIMAL(18,2) NOT NULL DEFAULT 0,[TaxAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[TotalAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[AmountPaid] DECIMAL(18,2) NOT NULL DEFAULT 0,[BalanceDue] DECIMAL(18,2) NOT NULL DEFAULT 0,[Currency] NVARCHAR(50) NULL DEFAULT ''USD'',[PaymentMethod] NVARCHAR(50) NULL,[PaymentReference] NVARCHAR(50) NULL,[Notes] NVARCHAR(2000) NULL,[ApprovedByUserId] INT NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_Invoices] PRIMARY KEY CLUSTERED ([InvoiceId] ASC),CONSTRAINT [FK_Invoices_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- Documents
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[Documents]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[Documents]([DocumentId] INT IDENTITY(1,1) NOT NULL,[DocumentNumber] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(2000) NULL,[DocumentType] NVARCHAR(50) NOT NULL,[Category] NVARCHAR(100) NOT NULL,[SubCategory] NVARCHAR(100) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Draft'',[Version] NVARCHAR(20) NOT NULL DEFAULT ''1.0'',[FilePath] NVARCHAR(500) NULL,[FileName] NVARCHAR(255) NULL,[FileExtension] NVARCHAR(50) NULL,[FileSizeKB] BIGINT NULL,[OwnerUserId] INT NOT NULL,[ReviewDate] DATE NULL,[ExpiryDate] DATE NULL,[IsControlled] BIT NOT NULL DEFAULT 0,[IsConfidential] BIT NOT NULL DEFAULT 0,[RetentionYears] INT NULL,[Keywords] NVARCHAR(500) NULL,[PlantId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),[ModifiedDate] DATETIME NULL,CONSTRAINT [PK_Documents] PRIMARY KEY CLUSTERED ([DocumentId] ASC))
END
GO

-- Notifications
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[Notifications]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[Notifications]([NotificationId] INT IDENTITY(1,1) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[Message] NVARCHAR(2000) NOT NULL,[NotificationType] NVARCHAR(50) NOT NULL,[Priority] NVARCHAR(50) NOT NULL DEFAULT ''Medium'',[Status] NVARCHAR(50) NOT NULL DEFAULT ''Unread'',[RecipientUserId] INT NOT NULL,[SenderUserId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),[ReadDate] DATETIME NULL,[ExpiresDate] DATETIME NULL,[ActionUrl] NVARCHAR(200) NULL,[ReferenceType] NVARCHAR(100) NULL,[ReferenceId] INT NULL,[IsRead] BIT NOT NULL DEFAULT 0,[IsDismissed] BIT NOT NULL DEFAULT 0,CONSTRAINT [PK_Notifications] PRIMARY KEY CLUSTERED ([NotificationId] ASC))
END
GO

-- Quality Inspections
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[QualityInspections]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[QualityInspections]([InspectionId] INT IDENTITY(1,1) NOT NULL,[InspectionNumber] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[InspectionType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT ''Scheduled'',[PlantId] INT NOT NULL,[EquipmentId] INT NULL,[InspectionDate] DATETIME NOT NULL,[InspectorId] INT NOT NULL,[OverallResult] NVARCHAR(50) NULL,[ScorePercent] DECIMAL(5,2) NULL,[Findings] NVARCHAR(4000) NULL,[Recommendations] NVARCHAR(2000) NULL,[FollowUpRequired] BIT NOT NULL DEFAULT 0,[FollowUpDate] DATE NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_QualityInspections] PRIMARY KEY CLUSTERED ([InspectionId] ASC),CONSTRAINT [FK_QualityInspections_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

-- KPI Dashboards
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[KPIDashboards]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[KPIDashboards]([DashboardId] INT IDENTITY(1,1) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[Description] NVARCHAR(500) NULL,[OwnerUserId] INT NOT NULL,[IsPublic] BIT NOT NULL DEFAULT 0,[IsDefault] BIT NOT NULL DEFAULT 0,[Layout] NVARCHAR(50) NULL,[RefreshIntervalSeconds] INT NULL,[PlantId] INT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),[ModifiedDate] DATETIME NULL,CONSTRAINT [PK_KPIDashboards] PRIMARY KEY CLUSTERED ([DashboardId] ASC))
END
GO

-- Performance Metrics
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N''[dbo].[PerformanceMetrics]'') AND type in (N''U''))
BEGIN
CREATE TABLE [dbo].[PerformanceMetrics]([MetricId] INT IDENTITY(1,1) NOT NULL,[MetricCode] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[Category] NVARCHAR(50) NOT NULL,[PlantId] INT NOT NULL,[MeasurementDate] DATE NOT NULL,[Value] DECIMAL(18,4) NOT NULL,[Unit] NVARCHAR(30) NULL,[TargetValue] DECIMAL(18,4) NULL,[PreviousValue] DECIMAL(18,4) NULL,[VariancePercent] DECIMAL(8,2) NULL,[Trend] NVARCHAR(50) NULL,[Status] NVARCHAR(50) NULL,[Notes] NVARCHAR(500) NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_PerformanceMetrics] PRIMARY KEY CLUSTERED ([MetricId] ASC),CONSTRAINT [FK_PerformanceMetrics_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

CREATE NONCLUSTERED INDEX [IX_PerformanceMetrics_PlantId_Date] ON [dbo].[PerformanceMetrics]([PlantId],[MeasurementDate] DESC)
GO

PRINT ''All remaining module tables created successfully.''
GO
