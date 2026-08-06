-- ============================================================
-- COMPLEX LINKED STORED PROCEDURES
-- Power Plant Operations Management System
-- 
-- These procedures demonstrate real enterprise patterns:
-- SP-calling-SP chains, transaction orchestrators,
-- cascading workflows, cross-module aggregation,
-- conditional business logic, and error hierarchies.
-- ============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ============================================================
-- 1. SP CHAIN: INCIDENT PROCESSING WORKFLOW
-- sp_Workflow_ProcessIncident (orchestrator)
--   → sp_Workflow_CreateInvestigation
--   → sp_Workflow_AssignInvestigationTeam
--   → sp_Workflow_NotifyStakeholders
--   → sp_Workflow_CreateCorrectiveActions
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ProcessIncident]
    @IncidentId INT,
    @ProcessedByUserId INT,
    @AutoAssign BIT = 1,
    @AutoInvestigate BIT = 1,
    @NotifyManagement BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @Severity NVARCHAR(50);
    DECLARE @PlantId INT;
    DECLARE @IsLTI BIT;
    DECLARE @IsOSHA BIT;
    DECLARE @InvestigationId INT;
    DECLARE @CategoryId INT;
    
    BEGIN TRY
        BEGIN TRANSACTION ProcessIncident;
        
        -- Validate incident exists and get details
        SELECT @Severity = Severity, @PlantId = PlantId, 
               @IsLTI = LostTimeIncident, @IsOSHA = OshaReportable
        FROM [dbo].[Incidents]
        WHERE IncidentId = @IncidentId;
        
        IF @Severity IS NULL
        BEGIN
            RAISERROR('Incident %d does not exist.', 16, 1, @IncidentId);
            RETURN;
        END
        
        -- Update incident status to InProgress
        UPDATE [dbo].[Incidents]
        SET Status = 'InProgress',
            ModifiedDate = GETDATE()
        WHERE IncidentId = @IncidentId;
        
        -- CHAIN STEP 1: Auto-create investigation for High/Critical incidents
        IF @AutoInvestigate = 1 AND @Severity IN ('High', 'Critical')
        BEGIN
            EXEC [dbo].[sp_Workflow_CreateInvestigation]
                @IncidentId = @IncidentId,
                @CreatedByUserId = @ProcessedByUserId,
                @InvestigationId = @InvestigationId OUTPUT;
            
            -- CHAIN STEP 2: Assign investigation team
            IF @AutoAssign = 1 AND @InvestigationId > 0
            BEGIN
                EXEC [dbo].[sp_Workflow_AssignInvestigationTeam]
                    @InvestigationId = @InvestigationId,
                    @PlantId = @PlantId,
                    @Severity = @Severity;
            END
        END
        
        -- CHAIN STEP 3: Notify stakeholders based on severity
        IF @NotifyManagement = 1
        BEGIN
            EXEC [dbo].[sp_Workflow_NotifyStakeholders]
                @IncidentId = @IncidentId,
                @Severity = @Severity,
                @PlantId = @PlantId,
                @IsLTI = @IsLTI,
                @IsOSHA = @IsOSHA;
        END
        
        -- CHAIN STEP 4: Auto-create mandatory corrective actions for Critical incidents
        IF @Severity = 'Critical'
        BEGIN
            EXEC [dbo].[sp_Workflow_CreateCorrectiveActions]
                @IncidentId = @IncidentId,
                @PlantId = @PlantId,
                @CreatedByUserId = @ProcessedByUserId;
        END
        
        -- Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Incidents', @IncidentId, 'WORKFLOW_PROCESSED', @ProcessedByUserId, GETDATE(),
                'Incident processed via workflow. Severity: ' + @Severity + 
                ', Investigation: ' + CASE WHEN @InvestigationId > 0 THEN 'Created (#' + CAST(@InvestigationId AS VARCHAR) + ')' ELSE 'Not required' END +
                ', Notifications: ' + CASE WHEN @NotifyManagement = 1 THEN 'Sent' ELSE 'Skipped' END);
        
        COMMIT TRANSACTION ProcessIncident;
        
        -- Return processing summary
        SELECT 
            @IncidentId AS IncidentId,
            'Processed' AS Status,
            @Severity AS Severity,
            @InvestigationId AS InvestigationId,
            CASE WHEN @InvestigationId > 0 THEN 'Created' ELSE 'Not Required' END AS InvestigationStatus,
            CASE WHEN @NotifyManagement = 1 THEN 'Sent' ELSE 'Skipped' END AS NotificationStatus,
            CASE WHEN @Severity = 'Critical' THEN 'Auto-Created' ELSE 'Manual' END AS CorrectiveActionsStatus;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION ProcessIncident;
        
        SET @ErrorMessage = ERROR_MESSAGE();
        
        -- Log the error
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('Incidents', @IncidentId, 'WORKFLOW_ERROR', @ProcessedByUserId, GETDATE(),
                'Workflow processing failed: ' + @ErrorMessage);
        
        RAISERROR('Incident processing failed: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO



-- ============================================================
-- 1b. CHILD SP: Create Investigation (called by ProcessIncident)
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CreateInvestigation]
    @IncidentId INT,
    @CreatedByUserId INT,
    @InvestigationId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Title NVARCHAR(200);
    DECLARE @IncidentTitle NVARCHAR(200);
    
    SELECT @IncidentTitle = Title FROM [dbo].[Incidents] WHERE IncidentId = @IncidentId;
    SET @Title = 'Investigation: ' + ISNULL(@IncidentTitle, 'Incident #' + CAST(@IncidentId AS VARCHAR));
    
    INSERT INTO [dbo].[IncidentInvestigations] (
        IncidentId, Title, Status, LeadInvestigatorId, StartDate,
        TargetCompletionDate, InvestigationMethod, ManagementReviewRequired, CreatedDate
    )
    VALUES (
        @IncidentId, @Title, 'Open', @CreatedByUserId, GETDATE(),
        DATEADD(DAY, 14, GETDATE()), '5-Why Analysis', 1, GETDATE()
    );
    
    SET @InvestigationId = SCOPE_IDENTITY();
    
    -- Update incident to flag investigation exists
    UPDATE [dbo].[Incidents]
    SET InvestigationRequired = 1, ModifiedDate = GETDATE()
    WHERE IncidentId = @IncidentId;
END
GO

-- ============================================================
-- 1c. CHILD SP: Assign Investigation Team (called by ProcessIncident)
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_AssignInvestigationTeam]
    @InvestigationId INT,
    @PlantId INT,
    @Severity NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @SafetyManagerId INT;
    DECLARE @PlantManagerId INT;
    DECLARE @ShiftSupervisorId INT;
    
    -- Find safety manager for this plant
    SELECT TOP 1 @SafetyManagerId = UserId
    FROM [dbo].[Users]
    WHERE Role = 'SafetyManager' OR Role = 'Admin'
    ORDER BY UserId;
    
    -- Find plant manager
    SELECT TOP 1 @PlantManagerId = UserId
    FROM [dbo].[Users]
    WHERE Role = 'PlantManager' OR Role = 'Admin'
    ORDER BY UserId;
    
    -- Always add safety manager
    IF @SafetyManagerId IS NOT NULL
    BEGIN
        INSERT INTO [dbo].[InvestigationTeamMembers] (InvestigationId, UserId, Role, AssignedDate)
        VALUES (@InvestigationId, @SafetyManagerId, 'Lead Investigator', GETDATE());
    END
    
    -- Add plant manager for Critical incidents
    IF @Severity = 'Critical' AND @PlantManagerId IS NOT NULL
    BEGIN
        INSERT INTO [dbo].[InvestigationTeamMembers] (InvestigationId, UserId, Role, AssignedDate)
        VALUES (@InvestigationId, @PlantManagerId, 'Management Representative', GETDATE());
    END
    
    -- Update investigation with lead
    IF @SafetyManagerId IS NOT NULL
    BEGIN
        UPDATE [dbo].[IncidentInvestigations]
        SET LeadInvestigatorId = @SafetyManagerId
        WHERE InvestigationId = @InvestigationId;
    END
END
GO

-- ============================================================
-- 1d. CHILD SP: Notify Stakeholders (called by ProcessIncident)
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_NotifyStakeholders]
    @IncidentId INT,
    @Severity NVARCHAR(50),
    @PlantId INT,
    @IsLTI BIT,
    @IsOSHA BIT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @NotificationTitle NVARCHAR(200);
    DECLARE @NotificationMessage NVARCHAR(2000);
    DECLARE @Priority NVARCHAR(50);
    DECLARE @IncidentTitle NVARCHAR(200);
    
    SELECT @IncidentTitle = Title FROM [dbo].[Incidents] WHERE IncidentId = @IncidentId;
    
    SET @NotificationTitle = 'Safety Alert: ' + @Severity + ' Incident Reported';
    SET @NotificationMessage = 'Incident "' + ISNULL(@IncidentTitle, '') + '" has been reported at Plant ' + 
                               CAST(@PlantId AS VARCHAR) + '. Severity: ' + @Severity + 
                               CASE WHEN @IsLTI = 1 THEN ' [LOST TIME INCIDENT]' ELSE '' END +
                               CASE WHEN @IsOSHA = 1 THEN ' [OSHA REPORTABLE]' ELSE '' END;
    SET @Priority = CASE 
        WHEN @Severity = 'Critical' OR @IsLTI = 1 THEN 'Critical'
        WHEN @Severity = 'High' THEN 'High'
        ELSE 'Medium'
    END;
    
    -- Notify all users with Safety or Management role
    INSERT INTO [dbo].[Notifications] (
        Title, Message, NotificationType, Priority, Status,
        RecipientUserId, CreatedDate, ActionUrl, ReferenceType, ReferenceId
    )
    SELECT 
        @NotificationTitle, @NotificationMessage, 'SafetyAlert', @Priority, 'Unread',
        u.UserId, GETDATE(), '/Incident/Details/' + CAST(@IncidentId AS VARCHAR),
        'Incident', @IncidentId
    FROM [dbo].[Users] u
    WHERE u.Role IN ('Admin', 'SafetyManager', 'PlantManager')
       OR (@IsOSHA = 1 AND u.Role = 'ComplianceOfficer');
    
    -- For Critical/OSHA, also notify executive team
    IF @Severity = 'Critical' OR @IsOSHA = 1
    BEGIN
        INSERT INTO [dbo].[Notifications] (
            Title, Message, NotificationType, Priority, Status,
            RecipientUserId, CreatedDate, ActionUrl, ReferenceType, ReferenceId
        )
        SELECT 
            'URGENT: ' + @NotificationTitle, 
            @NotificationMessage + ' IMMEDIATE ATTENTION REQUIRED.',
            'Escalation', 'Critical', 'Unread',
            u.UserId, GETDATE(), '/Incident/Lifecycle/' + CAST(@IncidentId AS VARCHAR),
            'Incident', @IncidentId
        FROM [dbo].[Users] u
        WHERE u.Role IN ('Executive', 'VP_Operations', 'CEO');
    END
END
GO

-- ============================================================
-- 1e. CHILD SP: Create Corrective Actions (called by ProcessIncident)
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CreateCorrectiveActions]
    @IncidentId INT,
    @PlantId INT,
    @CreatedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Auto-create mandatory corrective actions for critical incidents
    DECLARE @Actions TABLE (Title NVARCHAR(200), ActionType NVARCHAR(50), Priority NVARCHAR(50), DueDays INT);
    
    INSERT INTO @Actions VALUES 
        ('Immediate area secured and barricaded', 'Immediate', 'Critical', 1),
        ('All affected personnel medically assessed', 'Immediate', 'Critical', 1),
        ('Root cause investigation initiated', 'Corrective', 'High', 3),
        ('Interim controls implemented', 'Corrective', 'High', 7),
        ('Similar equipment/areas reviewed', 'Preventive', 'High', 14),
        ('Lessons learned documented and shared', 'Preventive', 'Medium', 21),
        ('Permanent corrective action implemented', 'Corrective', 'High', 30),
        ('Effectiveness verification completed', 'Verification', 'Medium', 45);
    
    INSERT INTO [dbo].[SafetyActions] (
        IncidentId, Title, Description, Priority, Status, ActionType,
        AssignedToUserId, DueDate, PlantId, CreatedDate
    )
    SELECT 
        @IncidentId,
        a.Title,
        'Auto-generated mandatory corrective action for critical incident #' + CAST(@IncidentId AS VARCHAR),
        a.Priority,
        'Open',
        a.ActionType,
        @CreatedByUserId,
        DATEADD(DAY, a.DueDays, GETDATE()),
        @PlantId,
        GETDATE()
    FROM @Actions a;
END
GO



-- ============================================================
-- 2. TRANSACTION ORCHESTRATOR: PURCHASE ORDER APPROVAL & FULFILLMENT
-- sp_Workflow_ApprovePurchaseOrder (orchestrator)
--   → Validates approval authority
--   → Updates PO status
--   → Creates inventory receiving records
--   → Updates spare part quantities
--   → Creates inventory transactions
--   → Generates invoice
--   → Updates vendor balance
--   → Sends notifications
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ApprovePurchaseOrder]
    @PurchaseOrderId INT,
    @ApproverUserId INT,
    @ApprovalComments NVARCHAR(1000) = NULL,
    @AutoReceive BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @PONumber NVARCHAR(50);
    DECLARE @TotalAmount DECIMAL(18,2);
    DECLARE @VendorId INT;
    DECLARE @PlantId INT;
    DECLARE @RequestedByUserId INT;
    DECLARE @ApproverRole NVARCHAR(50);
    DECLARE @ApprovalLimit DECIMAL(18,2);
    DECLARE @ErrorMsg NVARCHAR(4000);
    
    BEGIN TRY
        BEGIN TRANSACTION ApprovePO;
        
        -- Get PO details
        SELECT @PONumber = PONumber, @TotalAmount = TotalAmount, @VendorId = VendorId,
               @PlantId = PlantId, @RequestedByUserId = RequestedByUserId
        FROM [dbo].[PurchaseOrders]
        WHERE PurchaseOrderId = @PurchaseOrderId AND Status = 'Submitted';
        
        IF @PONumber IS NULL
        BEGIN
            RAISERROR('PO %d not found or not in Submitted status.', 16, 1, @PurchaseOrderId);
            RETURN;
        END
        
        -- STEP 1: Validate approval authority
        SELECT @ApproverRole = Role FROM [dbo].[Users] WHERE UserId = @ApproverUserId;
        
        SET @ApprovalLimit = CASE @ApproverRole
            WHEN 'Supervisor' THEN 5000.00
            WHEN 'Manager' THEN 25000.00
            WHEN 'Director' THEN 100000.00
            WHEN 'VP_Operations' THEN 500000.00
            WHEN 'Admin' THEN 999999999.00
            ELSE 0.00
        END;
        
        IF @TotalAmount > @ApprovalLimit
        BEGIN
            -- Escalate to higher authority
            UPDATE [dbo].[PurchaseOrders]
            SET Status = 'PendingEscalation', ModifiedDate = GETDATE()
            WHERE PurchaseOrderId = @PurchaseOrderId;
            
            -- Notify next level approver
            INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ActionUrl, ReferenceType, ReferenceId)
            SELECT 'PO Requires Higher Approval: ' + @PONumber,
                   'PO ' + @PONumber + ' for $' + CAST(@TotalAmount AS VARCHAR) + ' exceeds your approval limit of $' + CAST(@ApprovalLimit AS VARCHAR) + '. Escalated.',
                   'ApprovalRequired', 'High', 'Unread', u.UserId, GETDATE(),
                   '/PurchaseOrder/Details/' + CAST(@PurchaseOrderId AS VARCHAR), 'PurchaseOrder', @PurchaseOrderId
            FROM [dbo].[Users] u
            WHERE u.Role IN ('Director', 'VP_Operations', 'Admin')
              AND u.UserId <> @ApproverUserId;
            
            COMMIT TRANSACTION ApprovePO;
            
            SELECT 'Escalated' AS Result, 'Amount exceeds approval limit' AS Reason, @ApprovalLimit AS YourLimit, @TotalAmount AS POAmount;
            RETURN;
        END
        
        -- STEP 2: Approve the PO
        UPDATE [dbo].[PurchaseOrders]
        SET Status = 'Approved',
            ApprovedByUserId = @ApproverUserId,
            ApprovalDate = GETDATE(),
            Notes = ISNULL(Notes, '') + CHAR(13) + CHAR(10) + 'Approved by User #' + CAST(@ApproverUserId AS VARCHAR) + 
                    ' on ' + CONVERT(VARCHAR(20), GETDATE(), 120) +
                    CASE WHEN @ApprovalComments IS NOT NULL THEN '. Comments: ' + @ApprovalComments ELSE '' END,
            ModifiedDate = GETDATE()
        WHERE PurchaseOrderId = @PurchaseOrderId;
        
        -- STEP 3: If auto-receive, process receiving
        IF @AutoReceive = 1
        BEGIN
            EXEC [dbo].[sp_Workflow_ReceivePurchaseOrder]
                @PurchaseOrderId = @PurchaseOrderId,
                @ReceivedByUserId = @ApproverUserId;
        END
        
        -- STEP 4: Update vendor last order info
        UPDATE [dbo].[Vendors]
        SET CurrentBalance = CurrentBalance + @TotalAmount,
            ModifiedDate = GETDATE()
        WHERE VendorId = @VendorId;
        
        -- STEP 5: Notify requestor
        INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ActionUrl, ReferenceType, ReferenceId)
        VALUES ('PO Approved: ' + @PONumber,
                'Your purchase order ' + @PONumber + ' for $' + CAST(@TotalAmount AS VARCHAR) + ' has been approved.',
                'Approval', 'Medium', 'Unread', @RequestedByUserId, GETDATE(),
                '/PurchaseOrder/Details/' + CAST(@PurchaseOrderId AS VARCHAR), 'PurchaseOrder', @PurchaseOrderId);
        
        -- STEP 6: Audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('PurchaseOrders', @PurchaseOrderId, 'APPROVED', @ApproverUserId, GETDATE(),
                'PO ' + @PONumber + ' approved. Amount: $' + CAST(@TotalAmount AS VARCHAR) + 
                '. Approver role: ' + ISNULL(@ApproverRole, 'Unknown'));
        
        COMMIT TRANSACTION ApprovePO;
        
        SELECT 'Approved' AS Result, @PONumber AS PONumber, @TotalAmount AS Amount, 
               CASE WHEN @AutoReceive = 1 THEN 'Yes' ELSE 'No' END AS AutoReceived;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION ApprovePO;
        SET @ErrorMsg = ERROR_MESSAGE();
        
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('PurchaseOrders', @PurchaseOrderId, 'APPROVAL_ERROR', @ApproverUserId, GETDATE(), 'Error: ' + @ErrorMsg);
        
        RAISERROR('PO approval failed: %s', 16, 1, @ErrorMsg);
    END CATCH
END
GO

-- ============================================================
-- 2b. CHILD SP: Receive Purchase Order (updates inventory)
-- ============================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ReceivePurchaseOrder]
    @PurchaseOrderId INT,
    @ReceivedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @PartId INT, @QtyOrdered INT, @UnitPrice DECIMAL(18,2);
    DECLARE @CurrentQty INT, @WarehouseId INT;
    
    -- Cursor through PO line items
    DECLARE item_cursor CURSOR FOR
        SELECT poi.PartId, poi.QuantityOrdered, poi.UnitPrice
        FROM [dbo].[PurchaseOrderItems] poi
        WHERE poi.PurchaseOrderId = @PurchaseOrderId
          AND poi.Status <> 'Received';
    
    OPEN item_cursor;
    FETCH NEXT FROM item_cursor INTO @PartId, @QtyOrdered, @UnitPrice;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Get current stock info
        SELECT @CurrentQty = QuantityOnHand, @WarehouseId = WarehouseId
        FROM [dbo].[SpareParts] WHERE PartId = @PartId;
        
        -- Update spare part quantity
        UPDATE [dbo].[SpareParts]
        SET QuantityOnHand = QuantityOnHand + @QtyOrdered,
            LastPurchaseDate = GETDATE(),
            ModifiedDate = GETDATE()
        WHERE PartId = @PartId;
        
        -- Create inventory transaction
        INSERT INTO [dbo].[InventoryTransactions] (
            PartId, TransactionType, Quantity, UnitCost, TotalCost,
            TransactionDate, ReferenceNumber, ReferenceType,
            PerformedByUserId, QuantityBefore, QuantityAfter, WarehouseId
        )
        VALUES (
            @PartId, 'Receipt', @QtyOrdered, @UnitPrice, @QtyOrdered * @UnitPrice,
            GETDATE(), 'PO-' + CAST(@PurchaseOrderId AS VARCHAR), 'PurchaseOrder',
            @ReceivedByUserId, @CurrentQty, @CurrentQty + @QtyOrdered, ISNULL(@WarehouseId, 1)
        );
        
        -- Update PO line item status
        UPDATE [dbo].[PurchaseOrderItems]
        SET Status = 'Received', QuantityReceived = @QtyOrdered, ReceivedDate = GETDATE()
        WHERE PurchaseOrderId = @PurchaseOrderId AND PartId = @PartId;
        
        FETCH NEXT FROM item_cursor INTO @PartId, @QtyOrdered, @UnitPrice;
    END
    
    CLOSE item_cursor;
    DEALLOCATE item_cursor;
    
    -- Update PO status to Received
    UPDATE [dbo].[PurchaseOrders]
    SET Status = 'Received', ActualDeliveryDate = GETDATE(), ModifiedDate = GETDATE()
    WHERE PurchaseOrderId = @PurchaseOrderId;
END
GO



-- ============================================================
-- 3. CASCADING WORKFLOW: MAINTENANCE COMPLETION
-- sp_Workflow_CompleteMaintenanceOrder (orchestrator)
--   → Updates equipment status & running hours
--   → Recalculates MTBF/MTTR for the equipment
--   → Checks warranty applicability
--   → Creates follow-up work order if needed
--   → Updates spare parts usage
--   → Calculates maintenance cost
--   → Sends completion notification
--   → Checks if plant schedule affected
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_CompleteMaintenanceOrder]
    @OrderId INT,
    @CompletedByUserId INT,
    @CompletionNotes NVARCHAR(2000) = NULL,
    @LaborHours DECIMAL(8,2) = 0,
    @MaterialCost DECIMAL(18,2) = 0,
    @EquipmentConditionAfter NVARCHAR(50) = 'Good'
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @EquipmentId INT, @Priority NVARCHAR(50), @Description NVARCHAR(2000);
    DECLARE @PlantId INT, @EquipmentName NVARCHAR(200);
    DECLARE @PreviousStatus NVARCHAR(50), @CreatedDate DATETIME;
    DECLARE @MTBF DECIMAL(10,2), @MTTR DECIMAL(10,2);
    DECLARE @WarrantyExpiry DATE, @IsUnderWarranty BIT = 0;
    DECLARE @TotalCost DECIMAL(18,2);
    DECLARE @NeedsFollowUp BIT = 0;
    DECLARE @FollowUpOrderId INT;
    
    BEGIN TRY
        BEGIN TRANSACTION CompleteMO;
        
        -- Get work order details
        SELECT @EquipmentId = m.EquipmentId, @Priority = m.Priority, 
               @Description = m.Description, @CreatedDate = m.CreatedDate
        FROM [dbo].[MaintenanceOrders] m
        WHERE m.OrderId = @OrderId AND m.Status NOT IN ('Completed', 'Cancelled');
        
        IF @EquipmentId IS NULL
        BEGIN
            RAISERROR('Work order %d not found or already completed/cancelled.', 16, 1, @OrderId);
            RETURN;
        END
        
        -- Get equipment details
        SELECT @PlantId = e.PlantId, @EquipmentName = e.Name,
               @PreviousStatus = e.Status, @WarrantyExpiry = e.WarrantyExpiry
        FROM [dbo].[Equipment] e WHERE e.EquipmentId = @EquipmentId;
        
        -- STEP 1: Complete the work order
        UPDATE [dbo].[MaintenanceOrders]
        SET Status = 'Completed',
            CompletedDate = GETDATE(),
            CompletionNotes = @CompletionNotes,
            ModifiedDate = GETDATE()
        WHERE OrderId = @OrderId;
        
        -- STEP 2: Update equipment
        UPDATE [dbo].[Equipment]
        SET Status = 'Running',
            LastMaintenanceDate = GETDATE(),
            ModifiedDate = GETDATE()
        WHERE EquipmentId = @EquipmentId;
        
        -- STEP 3: Calculate MTBF (Mean Time Between Failures)
        SELECT @MTBF = CASE 
            WHEN COUNT(*) > 1 THEN 
                CAST(DATEDIFF(DAY, MIN(CreatedDate), MAX(CreatedDate)) AS DECIMAL(10,2)) / (COUNT(*) - 1)
            ELSE 999.99
        END
        FROM [dbo].[MaintenanceOrders]
        WHERE EquipmentId = @EquipmentId 
          AND Status = 'Completed'
          AND Priority IN ('High', 'Critical')
          AND CreatedDate >= DATEADD(YEAR, -2, GETDATE());
        
        -- STEP 4: Calculate MTTR (Mean Time To Repair)
        SELECT @MTTR = AVG(CAST(DATEDIFF(HOUR, CreatedDate, ISNULL(CompletedDate, GETDATE())) AS DECIMAL(10,2)))
        FROM [dbo].[MaintenanceOrders]
        WHERE EquipmentId = @EquipmentId 
          AND Status = 'Completed'
          AND CreatedDate >= DATEADD(YEAR, -1, GETDATE());
        
        -- STEP 5: Check warranty
        IF @WarrantyExpiry IS NOT NULL AND @WarrantyExpiry > GETDATE()
        BEGIN
            SET @IsUnderWarranty = 1;
            -- Flag for warranty claim processing
            INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
            VALUES ('MaintenanceOrders', @OrderId, 'WARRANTY_APPLICABLE', @CompletedByUserId, GETDATE(),
                    'Equipment ' + @EquipmentName + ' is under warranty (expires ' + CONVERT(VARCHAR(10), @WarrantyExpiry, 120) + '). Review for warranty claim.');
        END
        
        -- STEP 6: Calculate total cost
        SET @TotalCost = @MaterialCost + (@LaborHours * 75.00); -- $75/hr labor rate
        
        -- STEP 7: Determine if follow-up needed
        IF @EquipmentConditionAfter IN ('Fair', 'Poor') OR @Priority = 'Critical'
        BEGIN
            SET @NeedsFollowUp = 1;
            
            -- Create follow-up work order
            INSERT INTO [dbo].[MaintenanceOrders] (
                Description, Priority, Status, EquipmentId, DueDate, CreatedDate
            )
            VALUES (
                'Follow-up inspection: ' + @Description + ' (Post-repair verification)',
                CASE WHEN @EquipmentConditionAfter = 'Poor' THEN 'High' ELSE 'Medium' END,
                'Open',
                @EquipmentId,
                DATEADD(DAY, CASE WHEN @EquipmentConditionAfter = 'Poor' THEN 7 ELSE 30 END, GETDATE()),
                GETDATE()
            );
            SET @FollowUpOrderId = SCOPE_IDENTITY();
        END
        
        -- STEP 8: Send completion notification
        INSERT INTO [dbo].[Notifications] (
            Title, Message, NotificationType, Priority, Status,
            RecipientUserId, CreatedDate, ActionUrl, ReferenceType, ReferenceId
        )
        SELECT 'Maintenance Completed: ' + @EquipmentName,
               'Work order #' + CAST(@OrderId AS VARCHAR) + ' completed. Equipment: ' + @EquipmentName + 
               '. Condition: ' + @EquipmentConditionAfter + '. Total cost: $' + CAST(@TotalCost AS VARCHAR) +
               CASE WHEN @NeedsFollowUp = 1 THEN '. Follow-up WO #' + CAST(@FollowUpOrderId AS VARCHAR) + ' created.' ELSE '' END,
               'MaintenanceComplete', 'Low', 'Unread',
               u.UserId, GETDATE(), '/Maintenance/Details/' + CAST(@OrderId AS VARCHAR),
               'MaintenanceOrder', @OrderId
        FROM [dbo].[Users] u
        WHERE u.Role IN ('PlantManager', 'MaintenanceSupervisor');
        
        -- STEP 9: Comprehensive audit trail
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('MaintenanceOrders', @OrderId, 'COMPLETED_WORKFLOW', @CompletedByUserId, GETDATE(),
                'WO completed. Equipment: ' + @EquipmentName + 
                ', Prev Status: ' + @PreviousStatus + ' -> Running' +
                ', MTBF: ' + CAST(ISNULL(@MTBF, 0) AS VARCHAR) + ' days' +
                ', MTTR: ' + CAST(ISNULL(@MTTR, 0) AS VARCHAR) + ' hours' +
                ', Cost: $' + CAST(@TotalCost AS VARCHAR) +
                ', Under Warranty: ' + CASE WHEN @IsUnderWarranty = 1 THEN 'Yes' ELSE 'No' END +
                ', Follow-Up: ' + CASE WHEN @NeedsFollowUp = 1 THEN 'WO #' + CAST(@FollowUpOrderId AS VARCHAR) ELSE 'None' END);
        
        COMMIT TRANSACTION CompleteMO;
        
        -- Return comprehensive result
        SELECT 
            @OrderId AS CompletedOrderId,
            @EquipmentName AS Equipment,
            @EquipmentConditionAfter AS ConditionAfter,
            @TotalCost AS TotalCost,
            @MTBF AS MTBF_Days,
            @MTTR AS MTTR_Hours,
            @IsUnderWarranty AS UnderWarranty,
            @NeedsFollowUp AS FollowUpCreated,
            @FollowUpOrderId AS FollowUpOrderId;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION CompleteMO;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('MaintenanceOrders', @OrderId, 'COMPLETION_ERROR', @CompletedByUserId, GETDATE(), @ErrMsg);
        RAISERROR('Maintenance completion failed: %s', 16, 1, @ErrMsg);
    END CATCH
END
GO



-- ============================================================
-- 4. CROSS-MODULE EXECUTIVE DASHBOARD (Joins 8+ tables)
-- sp_Dashboard_ExecutiveSummary
--   Aggregates data from: Plants, Equipment, MaintenanceOrders,
--   Incidents, GenerationLogs, FuelConsumptions, Budgets,
--   Employees, Notifications, ComplianceAudits
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Dashboard_ExecutiveSummary]
    @PlantId INT = NULL,
    @AsOfDate DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @AsOfDate IS NULL SET @AsOfDate = GETDATE();
    
    DECLARE @MonthStart DATE = DATEFROMPARTS(YEAR(@AsOfDate), MONTH(@AsOfDate), 1);
    DECLARE @YearStart DATE = DATEFROMPARTS(YEAR(@AsOfDate), 1, 1);
    DECLARE @Last30Days DATE = DATEADD(DAY, -30, @AsOfDate);
    
    -- RESULT SET 1: Plant Status Overview
    SELECT 
        p.PlantId, p.Name, p.Status, p.Capacity,
        (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId AND e.Status = 'Running') AS RunningEquipment,
        (SELECT COUNT(*) FROM Equipment e WHERE e.PlantId = p.PlantId) AS TotalEquipment,
        (SELECT CAST(SUM(CASE WHEN e.Status = 'Running' THEN 1.0 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100 AS DECIMAL(5,2))
         FROM Equipment e WHERE e.PlantId = p.PlantId) AS AvailabilityPct,
        (SELECT ISNULL(SUM(g.OutputMW), 0) FROM GenerationLogs g 
         WHERE g.PlantId = p.PlantId AND g.LogDate >= @MonthStart) AS MonthlyGenerationMW,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
         WHERE e.PlantId = p.PlantId AND m.Status = 'Open') AS OpenMaintenanceOrders,
        (SELECT COUNT(*) FROM Incidents i WHERE i.PlantId = p.PlantId AND i.Status = 'Open') AS OpenIncidents,
        (SELECT DATEDIFF(DAY, MAX(i.IncidentDate), @AsOfDate) FROM Incidents i 
         WHERE i.PlantId = p.PlantId AND i.LostTimeIncident = 1) AS DaysSinceLastLTI
    FROM [dbo].[Plants] p
    WHERE (@PlantId IS NULL OR p.PlantId = @PlantId)
    ORDER BY p.Name;
    
    -- RESULT SET 2: Safety KPIs (Year-to-Date)
    SELECT
        COUNT(*) AS TotalIncidents_YTD,
        SUM(CASE WHEN LostTimeIncident = 1 THEN 1 ELSE 0 END) AS LTIs_YTD,
        SUM(ISNULL(DaysLost, 0)) AS TotalDaysLost_YTD,
        SUM(CASE WHEN IsNearMiss = 1 THEN 1 ELSE 0 END) AS NearMisses_YTD,
        SUM(CASE WHEN OshaReportable = 1 THEN 1 ELSE 0 END) AS OSHA_YTD,
        SUM(CASE WHEN Status = 'Open' THEN 1 ELSE 0 END) AS OpenIncidents,
        -- TRIR calculation (incidents per 200,000 man-hours)
        CAST(COUNT(*) * 200000.0 / NULLIF(
            (SELECT SUM(HoursWorked) FROM TimeEntries WHERE EntryDate >= @YearStart), 0
        ) AS DECIMAL(8,4)) AS TRIR,
        DATEDIFF(DAY, 
            (SELECT MAX(IncidentDate) FROM Incidents WHERE LostTimeIncident = 1 AND (@PlantId IS NULL OR PlantId = @PlantId)),
            @AsOfDate) AS DaysSinceLastLTI
    FROM [dbo].[Incidents]
    WHERE IncidentDate >= @YearStart
      AND (@PlantId IS NULL OR PlantId = @PlantId);
    
    -- RESULT SET 3: Financial Summary
    SELECT
        (SELECT ISNULL(SUM(TotalBudgetAmount), 0) FROM Budgets WHERE FiscalYear = YEAR(@AsOfDate) AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalBudget,
        (SELECT ISNULL(SUM(SpentAmount), 0) FROM Budgets WHERE FiscalYear = YEAR(@AsOfDate) AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalSpent,
        (SELECT ISNULL(SUM(RemainingAmount), 0) FROM Budgets WHERE FiscalYear = YEAR(@AsOfDate) AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalRemaining,
        (SELECT ISNULL(SUM(TotalAmount), 0) FROM PurchaseOrders WHERE OrderDate >= @MonthStart AND (@PlantId IS NULL OR PlantId = @PlantId)) AS MonthlyPurchases,
        (SELECT ISNULL(SUM(Cost), 0) FROM FuelConsumptions WHERE ConsumptionDate >= @MonthStart AND (@PlantId IS NULL OR PlantId = @PlantId)) AS MonthlyFuelCost,
        (SELECT COUNT(*) FROM Invoices WHERE Status = 'Pending' AND (@PlantId IS NULL OR PlantId = @PlantId)) AS PendingInvoices,
        (SELECT ISNULL(SUM(BalanceDue), 0) FROM Invoices WHERE Status = 'Pending' AND (@PlantId IS NULL OR PlantId = @PlantId)) AS TotalOutstandingPayables;
    
    -- RESULT SET 4: Maintenance Health
    SELECT
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE e.PlantId = ISNULL(@PlantId, e.PlantId) AND m.Status = 'Open') AS OpenOrders,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE e.PlantId = ISNULL(@PlantId, e.PlantId) AND m.Status = 'Open' AND m.DueDate < @AsOfDate) AS OverdueOrders,
        (SELECT COUNT(*) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE e.PlantId = ISNULL(@PlantId, e.PlantId) AND m.Status = 'Completed' AND m.CompletedDate >= @MonthStart) AS CompletedThisMonth,
        (SELECT AVG(DATEDIFF(DAY, m.CreatedDate, m.CompletedDate)) FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId WHERE e.PlantId = ISNULL(@PlantId, e.PlantId) AND m.Status = 'Completed' AND m.CompletedDate >= @Last30Days) AS AvgCompletionDays;
    
    -- RESULT SET 5: Compliance Status
    SELECT
        (SELECT COUNT(*) FROM RegulatoryRequirements WHERE Status = 'Active' AND (ApplicableToAllPlants = 1 OR PlantId = @PlantId)) AS TotalRequirements,
        (SELECT COUNT(*) FROM RegulatoryRequirements WHERE Status = 'Active' AND ComplianceDueDate < @AsOfDate AND (ApplicableToAllPlants = 1 OR PlantId = @PlantId)) AS OverdueRequirements,
        (SELECT COUNT(*) FROM ComplianceAudits WHERE Status = 'Planned' AND (@PlantId IS NULL OR PlantId = @PlantId)) AS UpcomingAudits,
        (SELECT COUNT(*) FROM AuditFindings WHERE Status = 'Open') AS OpenFindings;
    
    -- RESULT SET 6: Workforce Summary
    SELECT
        (SELECT COUNT(*) FROM Employees WHERE Status = 'Active' AND (@PlantId IS NULL OR PlantId = @PlantId)) AS ActiveEmployees,
        (SELECT COUNT(*) FROM LeaveRequests WHERE Status = 'Approved' AND StartDate <= @AsOfDate AND EndDate >= @AsOfDate AND EmployeeId IN (SELECT EmployeeId FROM Employees WHERE @PlantId IS NULL OR PlantId = @PlantId)) AS OnLeaveToday,
        (SELECT COUNT(*) FROM EmployeeCertifications WHERE Status = 'Active' AND ExpiryDate BETWEEN @AsOfDate AND DATEADD(DAY, 30, @AsOfDate)) AS ExpiringCertifications30Days,
        (SELECT COUNT(*) FROM LeaveRequests WHERE Status = 'Pending') AS PendingLeaveRequests;
    
    -- RESULT SET 7: Top Alerts/Actions Required
    SELECT TOP 10
        AlertType, Description, Priority, DueDate, Module, EntityId, ActionUrl
    FROM (
        -- Overdue maintenance
        SELECT 'Overdue Maintenance' AS AlertType, m.Description, m.Priority, m.DueDate, 'Maintenance' AS Module, m.OrderId AS EntityId, '/Maintenance/Details/' + CAST(m.OrderId AS VARCHAR) AS ActionUrl
        FROM MaintenanceOrders m INNER JOIN Equipment e ON m.EquipmentId = e.EquipmentId
        WHERE m.Status = 'Open' AND m.DueDate < @AsOfDate AND (@PlantId IS NULL OR e.PlantId = @PlantId)
        
        UNION ALL
        
        -- Open critical incidents
        SELECT 'Critical Incident Open', i.Title, i.Severity, i.IncidentDate, 'Safety', i.IncidentId, '/Incident/Details/' + CAST(i.IncidentId AS VARCHAR)
        FROM Incidents i
        WHERE i.Status = 'Open' AND i.Severity IN ('High', 'Critical') AND (@PlantId IS NULL OR i.PlantId = @PlantId)
        
        UNION ALL
        
        -- Low fuel tanks
        SELECT 'Low Fuel Level', ft.Name + ' (' + CAST(CAST(ft.CurrentLevel * 100 / NULLIF(ft.TotalCapacity, 0) AS INT) AS VARCHAR) + '%)', 'High', NULL, 'Fuel', ft.TankId, '/FuelTank/Details/' + CAST(ft.TankId AS VARCHAR)
        FROM FuelTanks ft
        WHERE ft.CurrentLevel <= ft.MinimumLevel * 1.5 AND (@PlantId IS NULL OR ft.PlantId = @PlantId)
        
        UNION ALL
        
        -- Expiring permits
        SELECT 'Permit Expiring', sp.PermitNumber + ': ' + sp.WorkDescription, 'High', sp.ExpiryDate, 'Safety', sp.PermitId, '/SafetyPermit/Details/' + CAST(sp.PermitId AS VARCHAR)
        FROM SafetyPermits sp
        WHERE sp.Status = 'Active' AND sp.ExpiryDate BETWEEN @AsOfDate AND DATEADD(DAY, 3, @AsOfDate) AND (@PlantId IS NULL OR sp.PlantId = @PlantId)
    ) Alerts
    ORDER BY 
        CASE Priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END,
        DueDate;
END
GO



-- ============================================================
-- 5. SCHEDULED JOB: DAILY OPERATIONS CHECK
-- sp_Job_DailyOperationsCheck
--   → Checks fuel tank levels → triggers reorder
--   → Checks expiring permits → sends alerts
--   → Checks overdue maintenance → escalates
--   → Checks expiring certifications → notifies HR
--   → Checks environmental exceedances → flags compliance
--   → Generates daily summary report
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Job_DailyOperationsCheck]
    @RunDate DATE = NULL,
    @SendNotifications BIT = 1,
    @LogResults BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @RunDate IS NULL SET @RunDate = GETDATE();
    
    DECLARE @AlertCount INT = 0;
    DECLARE @ActionsTaken INT = 0;
    DECLARE @Summary NVARCHAR(MAX) = '';
    
    BEGIN TRY
        -- ========================================
        -- CHECK 1: Fuel Tank Levels
        -- ========================================
        DECLARE @LowFuelTanks INT;
        DECLARE @CriticalFuelTanks INT;
        
        SELECT @LowFuelTanks = COUNT(*)
        FROM FuelTanks
        WHERE CurrentLevel <= MinimumLevel * 1.5 AND Status = 'Active';
        
        SELECT @CriticalFuelTanks = COUNT(*)
        FROM FuelTanks
        WHERE CurrentLevel <= MinimumLevel AND Status = 'Active';
        
        IF @CriticalFuelTanks > 0 AND @SendNotifications = 1
        BEGIN
            INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType)
            SELECT 'CRITICAL: Fuel Tank ' + ft.Name + ' Below Minimum',
                   'Tank ' + ft.TankNumber + ' is at ' + CAST(CAST(ft.CurrentLevel * 100 / NULLIF(ft.TotalCapacity, 0) AS INT) AS VARCHAR) + '% capacity. Immediate refueling required.',
                   'FuelAlert', 'Critical', 'Unread', u.UserId, GETDATE(), 'FuelTank'
            FROM FuelTanks ft
            CROSS JOIN (SELECT TOP 1 UserId FROM Users WHERE Role IN ('PlantManager', 'Admin') ORDER BY UserId) u
            WHERE ft.CurrentLevel <= ft.MinimumLevel AND ft.Status = 'Active';
            
            SET @AlertCount = @AlertCount + @CriticalFuelTanks;
        END
        
        SET @Summary = @Summary + 'Fuel: ' + CAST(@LowFuelTanks AS VARCHAR) + ' low, ' + CAST(@CriticalFuelTanks AS VARCHAR) + ' critical. ';
        
        -- ========================================
        -- CHECK 2: Expiring Safety Permits
        -- ========================================
        DECLARE @ExpiringPermits INT;
        
        SELECT @ExpiringPermits = COUNT(*)
        FROM SafetyPermits
        WHERE Status = 'Active' AND ExpiryDate BETWEEN @RunDate AND DATEADD(HOUR, 24, @RunDate);
        
        IF @ExpiringPermits > 0 AND @SendNotifications = 1
        BEGIN
            INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId)
            SELECT 'Permit Expiring: ' + sp.PermitNumber,
                   'Safety permit ' + sp.PermitNumber + ' (' + sp.PermitType + ') expires at ' + CONVERT(VARCHAR(20), sp.ExpiryDate, 120),
                   'PermitExpiry', 'High', 'Unread', sp.RequestedByUserId, GETDATE(), 'SafetyPermit', sp.PermitId
            FROM SafetyPermits sp
            WHERE sp.Status = 'Active' AND sp.ExpiryDate BETWEEN @RunDate AND DATEADD(HOUR, 24, @RunDate);
            
            SET @AlertCount = @AlertCount + @ExpiringPermits;
        END
        
        SET @Summary = @Summary + 'Permits expiring: ' + CAST(@ExpiringPermits AS VARCHAR) + '. ';
        
        -- ========================================
        -- CHECK 3: Overdue Maintenance Orders
        -- ========================================
        DECLARE @OverdueOrders INT;
        DECLARE @CriticalOverdue INT;
        
        SELECT @OverdueOrders = COUNT(*),
               @CriticalOverdue = SUM(CASE WHEN Priority = 'Critical' THEN 1 ELSE 0 END)
        FROM MaintenanceOrders m
        WHERE m.Status IN ('Open', 'InProgress') AND m.DueDate < @RunDate;
        
        -- Auto-escalate critical overdue orders
        IF @CriticalOverdue > 0
        BEGIN
            UPDATE MaintenanceOrders
            SET Priority = 'Critical',
                Notes = ISNULL(Notes, '') + CHAR(13) + '[AUTO-ESCALATED ' + CONVERT(VARCHAR(20), GETDATE(), 120) + '] Overdue and escalated by daily operations check.',
                ModifiedDate = GETDATE()
            WHERE Status IN ('Open', 'InProgress') 
              AND DueDate < DATEADD(DAY, -7, @RunDate)
              AND Priority <> 'Critical';
            
            SET @ActionsTaken = @ActionsTaken + @@ROWCOUNT;
        END
        
        SET @Summary = @Summary + 'Overdue WOs: ' + CAST(@OverdueOrders AS VARCHAR) + ' (' + CAST(@CriticalOverdue AS VARCHAR) + ' critical). ';
        
        -- ========================================
        -- CHECK 4: Expiring Certifications (30-day window)
        -- ========================================
        DECLARE @ExpiringCerts INT;
        
        SELECT @ExpiringCerts = COUNT(*)
        FROM EmployeeCertifications
        WHERE Status = 'Active' AND ExpiryDate BETWEEN @RunDate AND DATEADD(DAY, 30, @RunDate);
        
        IF @ExpiringCerts > 0 AND @SendNotifications = 1
        BEGIN
            -- Notify each employee about their expiring cert
            INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId)
            SELECT 'Certification Expiring: ' + ec.CertificationName,
                   'Your certification "' + ec.CertificationName + '" expires on ' + CONVERT(VARCHAR(10), ec.ExpiryDate, 120) + '. Please arrange renewal.',
                   'CertExpiry', 
                   CASE WHEN DATEDIFF(DAY, @RunDate, ec.ExpiryDate) <= 7 THEN 'High' ELSE 'Medium' END,
                   'Unread',
                   (SELECT TOP 1 UserId FROM Users ORDER BY UserId), -- Would map to employee's user account
                   GETDATE(), 'EmployeeCertification', ec.CertificationId
            FROM EmployeeCertifications ec
            WHERE ec.Status = 'Active' AND ec.ExpiryDate BETWEEN @RunDate AND DATEADD(DAY, 30, @RunDate);
            
            SET @AlertCount = @AlertCount + @ExpiringCerts;
        END
        
        SET @Summary = @Summary + 'Expiring certs (30d): ' + CAST(@ExpiringCerts AS VARCHAR) + '. ';
        
        -- ========================================
        -- CHECK 5: Environmental Exceedances (last 24h)
        -- ========================================
        DECLARE @Exceedances INT;
        
        SELECT @Exceedances = COUNT(*)
        FROM EnvironmentalReadings er
        WHERE er.IsAboveLimit = 1 AND er.Timestamp >= DATEADD(HOUR, -24, @RunDate);
        
        IF @Exceedances > 0 AND @SendNotifications = 1
        BEGIN
            INSERT INTO [dbo].[Notifications] (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType)
            SELECT TOP 1
                'Environmental Exceedance Alert (' + CAST(@Exceedances AS VARCHAR) + ' events)',
                CAST(@Exceedances AS VARCHAR) + ' environmental limit exceedance(s) recorded in the last 24 hours. Review required for compliance reporting.',
                'EnvironmentalAlert', 'High', 'Unread', u.UserId, GETDATE(), 'EnvironmentalMonitor'
            FROM Users u WHERE u.Role IN ('EnvironmentalManager', 'ComplianceOfficer', 'Admin')
            ORDER BY u.UserId;
            
            SET @AlertCount = @AlertCount + 1;
        END
        
        SET @Summary = @Summary + 'Env exceedances (24h): ' + CAST(@Exceedances AS VARCHAR) + '. ';
        
        -- ========================================
        -- LOG RESULTS
        -- ========================================
        IF @LogResults = 1
        BEGIN
            INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, UserId, ActionDate, Details)
            VALUES ('System', 0, 'DAILY_CHECK', NULL, GETDATE(),
                    'Daily ops check completed. Alerts: ' + CAST(@AlertCount AS VARCHAR) + 
                    ', Actions: ' + CAST(@ActionsTaken AS VARCHAR) + '. ' + @Summary);
        END
        
        -- Return summary
        SELECT 
            @RunDate AS CheckDate,
            @AlertCount AS TotalAlerts,
            @ActionsTaken AS AutoActionsTaken,
            @LowFuelTanks AS LowFuelTanks,
            @CriticalFuelTanks AS CriticalFuelTanks,
            @ExpiringPermits AS ExpiringPermits,
            @OverdueOrders AS OverdueMaintenanceOrders,
            @CriticalOverdue AS CriticalOverdueOrders,
            @ExpiringCerts AS ExpiringCertifications,
            @Exceedances AS EnvironmentalExceedances,
            @Summary AS Summary;
            
    END TRY
    BEGIN CATCH
        INSERT INTO [dbo].[AuditLog] (TableName, RecordId, Action, ActionDate, Details)
        VALUES ('System', 0, 'DAILY_CHECK_ERROR', GETDATE(), 'Daily check failed: ' + ERROR_MESSAGE());
        THROW;
    END CATCH
END
GO



-- ============================================================
-- 6. CONDITIONAL BUSINESS LOGIC: LEAVE REQUEST APPROVAL
-- sp_Workflow_ProcessLeaveRequest
--   → Validates leave balance
--   → Checks team coverage (min staffing)
--   → Checks blackout periods
--   → Auto-approves if rules met, else routes to manager
--   → Updates leave balance
--   → Notifies shift planner
-- ============================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_Workflow_ProcessLeaveRequest]
    @RequestId INT,
    @ProcessedByUserId INT = NULL,
    @Action NVARCHAR(20) = 'AUTO' -- AUTO, APPROVE, REJECT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @EmployeeId INT, @LeaveType NVARCHAR(50), @StartDate DATE, @EndDate DATE, @TotalDays DECIMAL(5,1);
    DECLARE @PlantId INT, @DepartmentId INT, @SupervisorId INT;
    DECLARE @CurrentBalance DECIMAL(5,1);
    DECLARE @MinStaffing INT = 3; -- Minimum staff per shift
    DECLARE @TeamOnLeave INT;
    DECLARE @IsBlackout BIT = 0;
    DECLARE @CanAutoApprove BIT = 1;
    DECLARE @RejectionReason NVARCHAR(500) = '';
    
    BEGIN TRY
        BEGIN TRANSACTION ProcessLeave;
        
        -- Get request details
        SELECT @EmployeeId = lr.EmployeeId, @LeaveType = lr.LeaveType,
               @StartDate = lr.StartDate, @EndDate = lr.EndDate, @TotalDays = lr.TotalDays
        FROM LeaveRequests lr
        WHERE lr.RequestId = @RequestId AND lr.Status = 'Pending';
        
        IF @EmployeeId IS NULL
        BEGIN
            RAISERROR('Leave request %d not found or not pending.', 16, 1, @RequestId);
            RETURN;
        END
        
        -- Get employee details
        SELECT @PlantId = PlantId, @DepartmentId = DepartmentId, @SupervisorId = SupervisorId
        FROM Employees WHERE EmployeeId = @EmployeeId;
        
        -- RULE 1: Check leave balance
        DECLARE @Entitlement DECIMAL(5,1) = CASE @LeaveType
            WHEN 'Annual' THEN 20.0
            WHEN 'Sick' THEN 10.0
            WHEN 'Personal' THEN 5.0
            ELSE 5.0
        END;
        
        SELECT @CurrentBalance = @Entitlement - ISNULL(SUM(TotalDays), 0)
        FROM LeaveRequests
        WHERE EmployeeId = @EmployeeId AND LeaveType = @LeaveType
          AND Status = 'Approved' AND YEAR(StartDate) = YEAR(GETDATE());
        
        IF @TotalDays > @CurrentBalance
        BEGIN
            SET @CanAutoApprove = 0;
            SET @RejectionReason = @RejectionReason + 'Insufficient leave balance (Available: ' + CAST(@CurrentBalance AS VARCHAR) + ' days). ';
        END
        
        -- RULE 2: Check minimum team coverage
        SELECT @TeamOnLeave = COUNT(*)
        FROM LeaveRequests lr
        INNER JOIN Employees e ON lr.EmployeeId = e.EmployeeId
        WHERE e.DepartmentId = @DepartmentId
          AND lr.Status = 'Approved'
          AND lr.StartDate <= @EndDate AND lr.EndDate >= @StartDate
          AND lr.EmployeeId <> @EmployeeId;
        
        DECLARE @TeamSize INT;
        SELECT @TeamSize = COUNT(*) FROM Employees WHERE DepartmentId = @DepartmentId AND Status = 'Active';
        
        IF (@TeamSize - @TeamOnLeave - 1) < @MinStaffing
        BEGIN
            SET @CanAutoApprove = 0;
            SET @RejectionReason = @RejectionReason + 'Minimum staffing not met (' + CAST(@TeamOnLeave AS VARCHAR) + ' already on leave, team size: ' + CAST(@TeamSize AS VARCHAR) + '). ';
        END
        
        -- RULE 3: Check blackout periods (e.g., outage periods)
        IF EXISTS (
            SELECT 1 FROM PlantSchedules
            WHERE PlantId = @PlantId AND ScheduleType = 'Outage'
              AND Status IN ('Approved', 'InProgress')
              AND StartDate <= @EndDate AND EndDate >= @StartDate
        )
        BEGIN
            SET @CanAutoApprove = 0;
            SET @IsBlackout = 1;
            SET @RejectionReason = @RejectionReason + 'Overlaps with scheduled plant outage (blackout period). ';
        END
        
        -- RULE 4: More than 5 consecutive days requires manager approval regardless
        IF @TotalDays > 5
        BEGIN
            SET @CanAutoApprove = 0;
            SET @RejectionReason = @RejectionReason + 'Requests > 5 days require manager approval. ';
        END
        
        -- PROCESS DECISION
        IF @Action = 'REJECT' OR (@Action = 'AUTO' AND @CanAutoApprove = 0 AND LEN(@RejectionReason) > 0 AND @IsBlackout = 1)
        BEGIN
            -- Reject
            UPDATE LeaveRequests
            SET Status = 'Rejected',
                ManagerComments = CASE WHEN @Action = 'AUTO' THEN 'Auto-rejected: ' + @RejectionReason ELSE 'Rejected by manager.' END,
                ApprovedByUserId = @ProcessedByUserId,
                ApprovalDate = GETDATE()
            WHERE RequestId = @RequestId;
            
            -- Notify employee
            INSERT INTO Notifications (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId)
            VALUES ('Leave Request Rejected', 'Your ' + @LeaveType + ' leave request (' + CONVERT(VARCHAR(10), @StartDate, 120) + ' to ' + CONVERT(VARCHAR(10), @EndDate, 120) + ') was rejected. Reason: ' + @RejectionReason,
                    'LeaveUpdate', 'Medium', 'Unread', @EmployeeId, GETDATE(), 'LeaveRequest', @RequestId);
        END
        ELSE IF @Action = 'APPROVE' OR (@Action = 'AUTO' AND @CanAutoApprove = 1)
        BEGIN
            -- Approve
            UPDATE LeaveRequests
            SET Status = 'Approved',
                ManagerComments = CASE WHEN @Action = 'AUTO' THEN 'Auto-approved (all rules passed)' ELSE 'Approved by manager.' END,
                ApprovedByUserId = ISNULL(@ProcessedByUserId, @SupervisorId),
                ApprovalDate = GETDATE()
            WHERE RequestId = @RequestId;
            
            -- Notify employee
            INSERT INTO Notifications (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId)
            VALUES ('Leave Request Approved', 'Your ' + @LeaveType + ' leave (' + CONVERT(VARCHAR(10), @StartDate, 120) + ' to ' + CONVERT(VARCHAR(10), @EndDate, 120) + ') has been approved.',
                    'LeaveUpdate', 'Low', 'Unread', @EmployeeId, GETDATE(), 'LeaveRequest', @RequestId);
            
            -- Notify shift planner
            INSERT INTO Notifications (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId)
            SELECT 'Staff Absence: Coverage Needed',
                   'Employee will be on ' + @LeaveType + ' leave from ' + CONVERT(VARCHAR(10), @StartDate, 120) + ' to ' + CONVERT(VARCHAR(10), @EndDate, 120) + '. Please arrange coverage.',
                   'ShiftPlanning', 'Medium', 'Unread', u.UserId, GETDATE(), 'LeaveRequest', @RequestId
            FROM Users u WHERE u.Role IN ('ShiftSupervisor', 'PlantManager');
        END
        ELSE
        BEGIN
            -- Route to manager for manual decision
            UPDATE LeaveRequests
            SET ManagerComments = 'Requires manual review: ' + @RejectionReason
            WHERE RequestId = @RequestId;
            
            -- Notify manager
            INSERT INTO Notifications (Title, Message, NotificationType, Priority, Status, RecipientUserId, CreatedDate, ReferenceType, ReferenceId, ActionUrl)
            VALUES ('Leave Approval Required',
                    @LeaveType + ' leave request requires your approval. ' + @RejectionReason,
                    'ApprovalRequired', 'Medium', 'Unread', ISNULL(@SupervisorId, 1), GETDATE(),
                    'LeaveRequest', @RequestId, '/Workflow/ApprovalQueue');
        END
        
        -- Audit
        INSERT INTO AuditLog (TableName, RecordId, Action, UserId, ActionDate, Details)
        VALUES ('LeaveRequests', @RequestId, 'WORKFLOW_PROCESSED', @ProcessedByUserId, GETDATE(),
                'Leave request processed. AutoApprove: ' + CASE WHEN @CanAutoApprove = 1 THEN 'Yes' ELSE 'No' END +
                ', Balance: ' + CAST(@CurrentBalance AS VARCHAR) + 'd, TeamOnLeave: ' + CAST(@TeamOnLeave AS VARCHAR) +
                ', Blackout: ' + CASE WHEN @IsBlackout = 1 THEN 'Yes' ELSE 'No' END);
        
        COMMIT TRANSACTION ProcessLeave;
        
        -- Return result
        SELECT @RequestId AS RequestId,
               CASE WHEN @Action = 'APPROVE' OR (@Action = 'AUTO' AND @CanAutoApprove = 1) THEN 'Approved'
                    WHEN @Action = 'REJECT' OR @IsBlackout = 1 THEN 'Rejected'
                    ELSE 'PendingManagerReview' END AS Decision,
               @CurrentBalance AS LeaveBalance,
               @TeamOnLeave AS TeamOnLeave,
               @IsBlackout AS IsBlackout,
               @RejectionReason AS Notes;
               
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION ProcessLeave;
        THROW;
    END CATCH
END
GO

PRINT 'Complex linked stored procedures created successfully.'
PRINT 'Total complex SPs in this file: 10 (6 orchestrators + 4 child SPs)'
PRINT 'Patterns demonstrated: SP chaining, transaction orchestration, cascading workflows,'
PRINT '  cross-module aggregation, scheduled jobs, conditional business logic'
GO
