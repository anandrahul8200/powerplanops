-- ============================================================
-- Safety Module Tables
-- Power Plant Operations Management System
-- Created: 2024-01-15
-- Description: Tables for incident management, safety inspections,
--              permits, investigations, and corrective actions
-- ============================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Incidents Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Incidents]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[Incidents](
    [IncidentId] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](200) NOT NULL,
    [Description] [nvarchar](4000) NOT NULL,
    [IncidentDate] [datetime] NOT NULL,
    [Severity] [nvarchar](50) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Open',
    [Location] [nvarchar](100) NOT NULL,
    [RootCause] [nvarchar](500) NULL,
    [CorrectiveActions] [nvarchar](2000) NULL,
    [PreventiveMeasures] [nvarchar](2000) NULL,
    [ReportedByUserId] [int] NOT NULL,
    [AssignedToUserId] [int] NULL,
    [PlantId] [int] NOT NULL,
    [EquipmentId] [int] NULL,
    [InvestigationRequired] [bit] NOT NULL DEFAULT 0,
    [OshaReportable] [bit] NOT NULL DEFAULT 0,
    [LostTimeIncident] [bit] NOT NULL DEFAULT 0,
    [DaysLost] [int] NULL,
    [IsNearMiss] [bit] NOT NULL DEFAULT 0,
    [Category] [nvarchar](100) NULL,
    [WeatherConditions] [nvarchar](100) NULL,
    [WitnessesCount] [int] NOT NULL DEFAULT 0,
    [DateClosed] [datetime] NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    [ModifiedDate] [datetime] NULL,
    CONSTRAINT [PK_Incidents] PRIMARY KEY CLUSTERED ([IncidentId] ASC),
    CONSTRAINT [FK_Incidents_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId]),
    CONSTRAINT [FK_Incidents_Equipment] FOREIGN KEY([EquipmentId]) REFERENCES [dbo].[Equipment] ([EquipmentId]),
    CONSTRAINT [FK_Incidents_ReportedBy] FOREIGN KEY([ReportedByUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_Incidents_AssignedTo] FOREIGN KEY([AssignedToUserId]) REFERENCES [dbo].[Users] ([UserId])
)
END
GO

CREATE NONCLUSTERED INDEX [IX_Incidents_PlantId] ON [dbo].[Incidents]([PlantId] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Incidents_Status] ON [dbo].[Incidents]([Status] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Incidents_IncidentDate] ON [dbo].[Incidents]([IncidentDate] ASC)
GO
CREATE NONCLUSTERED INDEX [IX_Incidents_Severity] ON [dbo].[Incidents]([Severity] ASC)
GO

-- Incident Witnesses Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[IncidentWitnesses]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[IncidentWitnesses](
    [WitnessId] [int] IDENTITY(1,1) NOT NULL,
    [IncidentId] [int] NOT NULL,
    [WitnessName] [nvarchar](100) NOT NULL,
    [ContactInfo] [nvarchar](200) NULL,
    [Statement] [nvarchar](2000) NULL,
    [StatementDate] [datetime] NULL,
    [Department] [nvarchar](100) NULL,
    [JobTitle] [nvarchar](100) NULL,
    [IsEmployee] [bit] NOT NULL DEFAULT 1,
    [EmployeeId] [int] NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_IncidentWitnesses] PRIMARY KEY CLUSTERED ([WitnessId] ASC),
    CONSTRAINT [FK_IncidentWitnesses_Incidents] FOREIGN KEY([IncidentId]) REFERENCES [dbo].[Incidents] ([IncidentId])
)
END
GO

-- Incident Attachments Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[IncidentAttachments]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[IncidentAttachments](
    [AttachmentId] [int] IDENTITY(1,1) NOT NULL,
    [IncidentId] [int] NOT NULL,
    [FileName] [nvarchar](255) NOT NULL,
    [FilePath] [nvarchar](500) NOT NULL,
    [ContentType] [nvarchar](100) NULL,
    [FileSize] [bigint] NOT NULL DEFAULT 0,
    [Description] [nvarchar](500) NULL,
    [AttachmentType] [nvarchar](50) NULL,
    [UploadedByUserId] [int] NOT NULL,
    [UploadDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_IncidentAttachments] PRIMARY KEY CLUSTERED ([AttachmentId] ASC),
    CONSTRAINT [FK_IncidentAttachments_Incidents] FOREIGN KEY([IncidentId]) REFERENCES [dbo].[Incidents] ([IncidentId])
)
END
GO

-- Safety Inspections Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SafetyInspections]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SafetyInspections](
    [InspectionId] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](200) NOT NULL,
    [InspectionType] [nvarchar](100) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Scheduled',
    [PlantId] [int] NOT NULL,
    [AreaZone] [nvarchar](100) NULL,
    [InspectorId] [int] NOT NULL,
    [ScheduledDate] [datetime] NOT NULL,
    [CompletedDate] [datetime] NULL,
    [NextInspectionDate] [datetime] NULL,
    [FindingsSummary] [nvarchar](4000) NULL,
    [OverallScore] [decimal](5,2) NULL,
    [Passed] [bit] NULL,
    [CriticalFindingsCount] [int] NOT NULL DEFAULT 0,
    [NonCriticalFindingsCount] [int] NOT NULL DEFAULT 0,
    [CorrectiveActionsRequired] [nvarchar](2000) NULL,
    [FollowUpRequired] [bit] NOT NULL DEFAULT 0,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_SafetyInspections] PRIMARY KEY CLUSTERED ([InspectionId] ASC),
    CONSTRAINT [FK_SafetyInspections_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId]),
    CONSTRAINT [FK_SafetyInspections_Inspector] FOREIGN KEY([InspectorId]) REFERENCES [dbo].[Users] ([UserId])
)
END
GO

-- Safety Inspection Items Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SafetyInspectionItems]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SafetyInspectionItems](
    [ItemId] [int] IDENTITY(1,1) NOT NULL,
    [InspectionId] [int] NOT NULL,
    [CheckItem] [nvarchar](200) NOT NULL,
    [Category] [nvarchar](100) NOT NULL,
    [Result] [nvarchar](50) NOT NULL,
    [Comments] [nvarchar](1000) NULL,
    [RiskLevel] [nvarchar](50) NULL,
    [PhotoRequired] [bit] NOT NULL DEFAULT 0,
    [PhotoTaken] [bit] NOT NULL DEFAULT 0,
    [PhotoPath] [nvarchar](500) NULL,
    [CorrectiveActionRequired] [bit] NOT NULL DEFAULT 0,
    [SortOrder] [int] NOT NULL DEFAULT 0,
    CONSTRAINT [PK_SafetyInspectionItems] PRIMARY KEY CLUSTERED ([ItemId] ASC),
    CONSTRAINT [FK_SafetyInspectionItems_Inspections] FOREIGN KEY([InspectionId]) REFERENCES [dbo].[SafetyInspections] ([InspectionId])
)
END
GO

-- Safety Permits Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SafetyPermits]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SafetyPermits](
    [PermitId] [int] IDENTITY(1,1) NOT NULL,
    [PermitNumber] [nvarchar](50) NOT NULL,
    [PermitType] [nvarchar](100) NOT NULL,
    [WorkDescription] [nvarchar](200) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Requested',
    [PlantId] [int] NOT NULL,
    [Location] [nvarchar](100) NOT NULL,
    [RequestedByUserId] [int] NOT NULL,
    [ApprovedByUserId] [int] NULL,
    [IssueDate] [datetime] NULL,
    [ExpiryDate] [datetime] NOT NULL,
    [ClosedDate] [datetime] NULL,
    [SafetyPrecautions] [nvarchar](2000) NULL,
    [RequiredPPE] [nvarchar](1000) NULL,
    [HazardsIdentified] [nvarchar](1000) NULL,
    [GasTestingRequired] [bit] NOT NULL DEFAULT 0,
    [IsConfinedSpace] [bit] NOT NULL DEFAULT 0,
    [IsHotWork] [bit] NOT NULL DEFAULT 0,
    [IsWorkingAtHeights] [bit] NOT NULL DEFAULT 0,
    [ElectricalIsolationRequired] [bit] NOT NULL DEFAULT 0,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_SafetyPermits] PRIMARY KEY CLUSTERED ([PermitId] ASC),
    CONSTRAINT [FK_SafetyPermits_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId]),
    CONSTRAINT [FK_SafetyPermits_RequestedBy] FOREIGN KEY([RequestedByUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_SafetyPermits_ApprovedBy] FOREIGN KEY([ApprovedByUserId]) REFERENCES [dbo].[Users] ([UserId])
)
END
GO

CREATE UNIQUE NONCLUSTERED INDEX [IX_SafetyPermits_PermitNumber] ON [dbo].[SafetyPermits]([PermitNumber] ASC)
GO

-- Incident Investigations Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[IncidentInvestigations]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[IncidentInvestigations](
    [InvestigationId] [int] IDENTITY(1,1) NOT NULL,
    [IncidentId] [int] NOT NULL,
    [Title] [nvarchar](200) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Open',
    [LeadInvestigatorId] [int] NOT NULL,
    [StartDate] [datetime] NOT NULL,
    [TargetCompletionDate] [datetime] NULL,
    [ActualCompletionDate] [datetime] NULL,
    [Findings] [nvarchar](4000) NULL,
    [RootCauseAnalysis] [nvarchar](4000) NULL,
    [Recommendations] [nvarchar](4000) NULL,
    [InvestigationMethod] [nvarchar](100) NULL,
    [ContributingFactors] [nvarchar](2000) NULL,
    [ManagementReviewRequired] [bit] NOT NULL DEFAULT 0,
    [ManagementReviewed] [bit] NOT NULL DEFAULT 0,
    [ManagementReviewDate] [datetime] NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_IncidentInvestigations] PRIMARY KEY CLUSTERED ([InvestigationId] ASC),
    CONSTRAINT [FK_IncidentInvestigations_Incidents] FOREIGN KEY([IncidentId]) REFERENCES [dbo].[Incidents] ([IncidentId]),
    CONSTRAINT [FK_IncidentInvestigations_LeadInvestigator] FOREIGN KEY([LeadInvestigatorId]) REFERENCES [dbo].[Users] ([UserId])
)
END
GO

-- Safety Actions Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SafetyActions]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SafetyActions](
    [ActionId] [int] IDENTITY(1,1) NOT NULL,
    [IncidentId] [int] NULL,
    [Title] [nvarchar](200) NOT NULL,
    [Description] [nvarchar](2000) NOT NULL,
    [Priority] [nvarchar](50) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Open',
    [ActionType] [nvarchar](50) NOT NULL,
    [AssignedToUserId] [int] NOT NULL,
    [DueDate] [datetime] NOT NULL,
    [CompletionDate] [datetime] NULL,
    [CompletionNotes] [nvarchar](2000) NULL,
    [VerifiedByUserId] [int] NULL,
    [VerificationDate] [datetime] NULL,
    [CostEstimate] [decimal](18,2) NULL,
    [ActualCost] [decimal](18,2) NULL,
    [PlantId] [int] NOT NULL,
    [CreatedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_SafetyActions] PRIMARY KEY CLUSTERED ([ActionId] ASC),
    CONSTRAINT [FK_SafetyActions_Incidents] FOREIGN KEY([IncidentId]) REFERENCES [dbo].[Incidents] ([IncidentId]),
    CONSTRAINT [FK_SafetyActions_AssignedTo] FOREIGN KEY([AssignedToUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_SafetyActions_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants] ([PlantId])
)
END
GO

-- Permit Isolations Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PermitIsolations]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[PermitIsolations](
    [IsolationId] [int] IDENTITY(1,1) NOT NULL,
    [PermitId] [int] NOT NULL,
    [IsolationPoint] [nvarchar](100) NOT NULL,
    [IsolationType] [nvarchar](50) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'Pending',
    [LockNumber] [nvarchar](50) NULL,
    [TagNumber] [nvarchar](50) NULL,
    [IsolatedByUserId] [int] NULL,
    [IsolationDate] [datetime] NULL,
    [DeIsolatedByUserId] [int] NULL,
    [DeIsolationDate] [datetime] NULL,
    [Notes] [nvarchar](500) NULL,
    CONSTRAINT [PK_PermitIsolations] PRIMARY KEY CLUSTERED ([IsolationId] ASC),
    CONSTRAINT [FK_PermitIsolations_Permits] FOREIGN KEY([PermitId]) REFERENCES [dbo].[SafetyPermits] ([PermitId])
)
END
GO

-- Investigation Team Members Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[InvestigationTeamMembers]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[InvestigationTeamMembers](
    [MemberId] [int] IDENTITY(1,1) NOT NULL,
    [InvestigationId] [int] NOT NULL,
    [UserId] [int] NOT NULL,
    [Role] [nvarchar](100) NOT NULL,
    [AssignedDate] [datetime] NOT NULL DEFAULT GETDATE(),
    [Notes] [nvarchar](500) NULL,
    CONSTRAINT [PK_InvestigationTeamMembers] PRIMARY KEY CLUSTERED ([MemberId] ASC),
    CONSTRAINT [FK_InvestigationTeamMembers_Investigations] FOREIGN KEY([InvestigationId]) REFERENCES [dbo].[IncidentInvestigations] ([InvestigationId]),
    CONSTRAINT [FK_InvestigationTeamMembers_Users] FOREIGN KEY([UserId]) REFERENCES [dbo].[Users] ([UserId])
)
END
GO

PRINT 'Safety tables created successfully.'
GO
