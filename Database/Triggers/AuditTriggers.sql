-- ============================================================
-- Audit Triggers
-- Power Plant Operations Management System
-- ============================================================
SET ANSI_NULLS ON
GO

-- Audit Log Table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AuditLog]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[AuditLog](
    [AuditId] [bigint] IDENTITY(1,1) NOT NULL,
    [TableName] [nvarchar](100) NOT NULL,
    [RecordId] [int] NOT NULL,
    [Action] [nvarchar](20) NOT NULL,
    [UserId] [int] NULL,
    [ActionDate] [datetime] NOT NULL DEFAULT GETDATE(),
    [Details] [nvarchar](4000) NULL,
    [OldValues] [nvarchar](max) NULL,
    [NewValues] [nvarchar](max) NULL,
    [IPAddress] [nvarchar](50) NULL,
    CONSTRAINT [PK_AuditLog] PRIMARY KEY CLUSTERED ([AuditId] ASC)
)
END
GO

CREATE NONCLUSTERED INDEX [IX_AuditLog_TableName] ON [dbo].[AuditLog]([TableName], [RecordId])
GO
CREATE NONCLUSTERED INDEX [IX_AuditLog_ActionDate] ON [dbo].[AuditLog]([ActionDate] DESC)
GO

-- Trigger: Equipment Status Change Audit
CREATE OR ALTER TRIGGER [dbo].[tr_Equipment_StatusChange]
ON [dbo].[Equipment]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(Status)
    BEGIN
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, ActionDate, Details)
        SELECT 'Equipment', i.EquipmentId, 'STATUS_CHANGE', GETDATE(),
               'Status changed from ''' + d.Status + ''' to ''' + i.Status + ''' for equipment: ' + i.Name
        FROM inserted i
        INNER JOIN deleted d ON i.EquipmentId = d.EquipmentId
        WHERE i.Status <> d.Status;
    END
END
GO

-- Trigger: Incident Auto-Assign
CREATE OR ALTER TRIGGER [dbo].[tr_Incident_AfterInsert]
ON [dbo].[Incidents]
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
    SELECT 'Incidents', i.IncidentId, 'INSERT', i.ReportedByUserId, GETDATE(),
           'New incident reported: ' + i.Title + ' (Severity: ' + i.Severity + ')'
    FROM inserted i;
END
GO

-- Trigger: Maintenance Order Completion
CREATE OR ALTER TRIGGER [dbo].[tr_MaintenanceOrder_Completion]
ON [dbo].[MaintenanceOrders]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(Status)
    BEGIN
        -- Update Equipment last maintenance date when order completes
        UPDATE e
        SET e.LastMaintenanceDate = GETDATE()
        FROM Equipment e
        INNER JOIN inserted i ON e.EquipmentId = i.EquipmentId
        INNER JOIN deleted d ON i.OrderId = d.OrderId
        WHERE i.Status = 'Completed' AND d.Status <> 'Completed';
        
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, ActionDate, Details)
        SELECT 'MaintenanceOrders', i.OrderId, 'STATUS_CHANGE', GETDATE(),
               'Maintenance order status changed: ' + d.Status + ' -> ' + i.Status
        FROM inserted i
        INNER JOIN deleted d ON i.OrderId = d.OrderId
        WHERE i.Status <> d.Status;
    END
END
GO

-- Trigger: Safety Permit Expiry Check
CREATE OR ALTER TRIGGER [dbo].[tr_SafetyPermit_StatusUpdate]
ON [dbo].[SafetyPermits]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(Status)
    BEGIN
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, ActionDate, Details)
        SELECT 'SafetyPermits', i.PermitId, 'STATUS_CHANGE', GETDATE(),
               'Permit ' + i.PermitNumber + ' status: ' + d.Status + ' -> ' + i.Status
        FROM inserted i
        INNER JOIN deleted d ON i.PermitId = d.PermitId
        WHERE i.Status <> d.Status;
    END
END
GO

-- Trigger: Inventory Low Stock Alert
CREATE OR ALTER TRIGGER [dbo].[tr_SparePart_LowStock]
ON [dbo].[SpareParts]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(QuantityOnHand)
    BEGIN
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, ActionDate, Details)
        SELECT 'SpareParts', i.PartId, 'LOW_STOCK_ALERT', GETDATE(),
               'Part ' + i.PartNumber + ' (' + i.Name + ') quantity dropped to ' + CAST(i.QuantityOnHand AS NVARCHAR(10)) + ' (Reorder Point: ' + CAST(i.ReorderPoint AS NVARCHAR(10)) + ')'
        FROM inserted i
        INNER JOIN deleted d ON i.PartId = d.PartId
        WHERE i.QuantityOnHand <= i.ReorderPoint AND d.QuantityOnHand > d.ReorderPoint;
    END
END
GO

PRINT 'Audit triggers created (5 triggers + audit log table).'
GO
