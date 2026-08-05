-- ============================================================
-- Workforce/HR Module Tables
-- Power Plant Operations Management System
-- ============================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Departments]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[Departments](
    [DepartmentId] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Code] [nvarchar](20) NULL,
    [Description] [nvarchar](500) NULL,
    [ManagerId] [int] NULL,
    [PlantId] [int] NOT NULL,
    [AnnualBudget] [decimal](18,2) NULL,
    [CostCenter] [nvarchar](50) NULL,
    [Headcount] [int] NOT NULL DEFAULT 0,
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_Departments] PRIMARY KEY CLUSTERED ([DepartmentId] ASC),
    CONSTRAINT [FK_Departments_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId])
)
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Employees]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[Employees](
    [EmployeeId] [int] IDENTITY(1,1) NOT NULL,
    [EmployeeNumber] [nvarchar](20) NOT NULL,
    [FirstName] [nvarchar](100) NOT NULL,
    [LastName] [nvarchar](100) NOT NULL,
    [MiddleName] [nvarchar](100) NULL,
    [Email] [nvarchar](200) NOT NULL,
    [Phone] [nvarchar](20) NULL,
    [Mobile] [nvarchar](20) NULL,
    [DateOfBirth] [date] NULL,
    [HireDate] [date] NOT NULL,
    [TerminationDate] [date] NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Active',
    [JobTitle] [nvarchar](100) NOT NULL,
    [DepartmentId] [int] NOT NULL,
    [PlantId] [int] NOT NULL,
    [SupervisorId] [int] NULL,
    [EmploymentType] [nvarchar](50) NULL,
    [ShiftPattern] [nvarchar](50) NULL,
    [HourlyRate] [decimal](10,2) NULL,
    [AnnualSalary] [decimal](12,2) NULL,
    [Address] [nvarchar](500) NULL,
    [City] [nvarchar](100) NULL,
    [State] [nvarchar](50) NULL,
    [ZipCode] [nvarchar](20) NULL,
    [EmergencyContactName] [nvarchar](100) NULL,
    [EmergencyContactPhone] [nvarchar](20) NULL,
    [EmergencyContactRelationship] [nvarchar](100) NULL,
    [ActiveCertificationsCount] [int] NOT NULL DEFAULT 0,
    [YearsOfService] [decimal](5,2) NOT NULL DEFAULT 0,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    [ModifiedDate] [datetime] NULL,
    CONSTRAINT [PK_Employees] PRIMARY KEY CLUSTERED ([EmployeeId] ASC),
    CONSTRAINT [FK_Employees_Departments] FOREIGN KEY([DepartmentId]) REFERENCES [dbo].[Departments] ([DepartmentId]),
    CONSTRAINT [FK_Employees_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId]),
    CONSTRAINT [FK_Employees_Supervisor] FOREIGN KEY([SupervisorId]) REFERENCES [dbo].[Employees] ([EmployeeId])
)
END
GO

CREATE UNIQUE NONCLUSTERED INDEX [IX_Employees_EmployeeNumber] ON [dbo].[Employees]([EmployeeNumber] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Employees_DepartmentId] ON [dbo].[Employees]([DepartmentId] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Employees_PlantId] ON [dbo].[Employees]([PlantId] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Employees_Status] ON [dbo].[Employees]([Status] ASC)
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[EmployeeCertifications]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[EmployeeCertifications](
    [CertificationId] [int] IDENTITY(1,1) NOT NULL,
    [EmployeeId] [int] NOT NULL,
    [CertificationName] [nvarchar](200) NOT NULL,
    [IssuingAuthority] [nvarchar](100) NOT NULL,
    [CertificateNumber] [nvarchar](50) NULL,
    [IssueDate] [date] NOT NULL,
    [ExpiryDate] [date] NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Active',
    [Category] [nvarchar](100) NULL,
    [RenewalRequired] [bit] NOT NULL DEFAULT 0,
    [RenewalReminderDays] [int] NULL,
    [DocumentPath] [nvarchar](500) NULL,
    [Notes] [nvarchar](1000) NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_EmployeeCertifications] PRIMARY KEY CLUSTERED ([CertificationId] ASC),
    CONSTRAINT [FK_EmployeeCertifications_Employees] FOREIGN KEY([EmployeeId]) REFERENCES [dbo].[Employees] ([EmployeeId])
)
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[EmployeeShifts]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[EmployeeShifts](
    [ShiftId] [int] IDENTITY(1,1) NOT NULL,
    [EmployeeId] [int] NOT NULL,
    [ShiftType] [nvarchar](50) NOT NULL,
    [ShiftDate] [date] NOT NULL,
    [StartTime] [time] NOT NULL,
    [EndTime] [time] NOT NULL,
    [BreakDurationMinutes] [int] NOT NULL DEFAULT 0,
    [ActualStartTime] [time] NULL,
    [ActualEndTime] [time] NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Scheduled',
    [AreaAssignment] [nvarchar](100) NULL,
    [IsOvertime] [bit] NOT NULL DEFAULT 0,
    [Notes] [nvarchar](500) NULL,
    [PlantId] [int] NOT NULL,
    CONSTRAINT [PK_EmployeeShifts] PRIMARY KEY CLUSTERED ([ShiftId] ASC),
    CONSTRAINT [FK_EmployeeShifts_Employees] FOREIGN KEY([EmployeeId]) REFERENCES [dbo].[Employees] ([EmployeeId]),
    CONSTRAINT [FK_EmployeeShifts_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId])
)
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[TimeEntries]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[TimeEntries](
    [EntryId] [int] IDENTITY(1,1) NOT NULL,
    [EmployeeId] [int] NOT NULL,
    [EntryDate] [date] NOT NULL,
    [HoursWorked] [decimal](5,2) NOT NULL,
    [OvertimeHours] [decimal](5,2) NOT NULL DEFAULT 0,
    [WorkType] [nvarchar](50) NULL,
    [ProjectTask] [nvarchar](100) NULL,
    [CostCode] [nvarchar](50) NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Pending',
    [ApprovedByUserId] [int] NULL,
    [ApprovalDate] [datetime] NULL,
    [Notes] [nvarchar](500) NULL,
    [PlantId] [int] NOT NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_TimeEntries] PRIMARY KEY CLUSTERED ([EntryId] ASC),
    CONSTRAINT [FK_TimeEntries_Employees] FOREIGN KEY([EmployeeId]) REFERENCES [dbo].[Employees] ([EmployeeId]),
    CONSTRAINT [FK_TimeEntries_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId])
)
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[LeaveRequests]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[LeaveRequests](
    [RequestId] [int] IDENTITY(1,1) NOT NULL,
    [EmployeeId] [int] NOT NULL,
    [LeaveType] [nvarchar](50) NOT NULL,
    [StartDate] [date] NOT NULL,
    [EndDate] [date] NOT NULL,
    [TotalDays] [decimal](5,1) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Pending',
    [Reason] [nvarchar](1000) NULL,
    [ApprovedByUserId] [int] NULL,
    [ApprovalDate] [datetime] NULL,
    [ManagerComments] [nvarchar](500) NULL,
    [IsHalfDay] [bit] NOT NULL DEFAULT 0,
    [SubmittedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_LeaveRequests] PRIMARY KEY CLUSTERED ([RequestId] ASC),
    CONSTRAINT [FK_LeaveRequests_Employees] FOREIGN KEY([EmployeeId]) REFERENCES [dbo].[Employees] ([EmployeeId])
)
END
GO

PRINT 'Workforce tables created successfully.'
GO
