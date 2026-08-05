-- ============================================================
-- Inventory & Fuel Module Tables
-- ============================================================
SET ANSI_NULLS ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Warehouses]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[Warehouses]([WarehouseId] INT IDENTITY(1,1) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[Code] NVARCHAR(20) NULL,[Address] NVARCHAR(500) NULL,[PlantId] INT NOT NULL,[ManagerName] NVARCHAR(100) NULL,[ContactPhone] NVARCHAR(20) NULL,[TotalCapacity] INT NOT NULL DEFAULT 0,[UsedCapacity] INT NOT NULL DEFAULT 0,[IsActive] BIT NOT NULL DEFAULT 1,[Notes] NVARCHAR(500) NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_Warehouses] PRIMARY KEY CLUSTERED ([WarehouseId] ASC),CONSTRAINT [FK_Warehouses_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SpareParts]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SpareParts]([PartId] INT IDENTITY(1,1) NOT NULL,[PartNumber] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(200) NOT NULL,[Description] NVARCHAR(2000) NULL,[Category] NVARCHAR(100) NOT NULL,[SubCategory] NVARCHAR(100) NULL,[UnitOfMeasure] NVARCHAR(30) NOT NULL,[UnitCost] DECIMAL(18,2) NOT NULL DEFAULT 0,[QuantityOnHand] INT NOT NULL DEFAULT 0,[MinimumStockLevel] INT NOT NULL DEFAULT 0,[MaximumStockLevel] INT NOT NULL DEFAULT 0,[ReorderPoint] INT NOT NULL DEFAULT 0,[ReorderQuantity] INT NOT NULL DEFAULT 0,[LeadTimeDays] INT NOT NULL DEFAULT 0,[Manufacturer] NVARCHAR(100) NULL,[ManufacturerPartNumber] NVARCHAR(50) NULL,[PreferredVendor] NVARCHAR(100) NULL,[PreferredVendorId] INT NULL,[StorageLocation] NVARCHAR(100) NULL,[BinNumber] NVARCHAR(50) NULL,[IsCritical] BIT NOT NULL DEFAULT 0,[IsActive] BIT NOT NULL DEFAULT 1,[ABCClassification] NVARCHAR(50) NULL,[LastPurchaseDate] DATE NULL,[LastUsedDate] DATE NULL,[ShelfLifeDays] INT NULL,[WeightKg] DECIMAL(10,2) NULL,[WarehouseId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),[ModifiedDate] DATETIME NULL,CONSTRAINT [PK_SpareParts] PRIMARY KEY CLUSTERED ([PartId] ASC),CONSTRAINT [FK_SpareParts_Warehouses] FOREIGN KEY([WarehouseId]) REFERENCES [dbo].[Warehouses]([WarehouseId]))
END
GO

CREATE UNIQUE NONCLUSTERED INDEX [IX_SpareParts_PartNumber] ON [dbo].[SpareParts]([PartNumber] ASC)
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[PurchaseOrders]([PurchaseOrderId] INT IDENTITY(1,1) NOT NULL,[PONumber] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Draft',[VendorId] INT NOT NULL,[OrderDate] DATE NOT NULL,[ExpectedDeliveryDate] DATE NULL,[ActualDeliveryDate] DATE NULL,[Subtotal] DECIMAL(18,2) NOT NULL DEFAULT 0,[TaxAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[ShippingCost] DECIMAL(18,2) NOT NULL DEFAULT 0,[TotalAmount] DECIMAL(18,2) NOT NULL DEFAULT 0,[PaymentTerms] NVARCHAR(50) NULL,[ShippingMethod] NVARCHAR(50) NULL,[ShippingAddress] NVARCHAR(500) NULL,[RequestedByUserId] INT NOT NULL,[ApprovedByUserId] INT NULL,[ApprovalDate] DATETIME NULL,[Notes] NVARCHAR(2000) NULL,[Priority] NVARCHAR(50) NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_PurchaseOrders] PRIMARY KEY CLUSTERED ([PurchaseOrderId] ASC),CONSTRAINT [FK_PurchaseOrders_Vendors] FOREIGN KEY([VendorId]) REFERENCES [dbo].[Vendors]([VendorId]),CONSTRAINT [FK_PurchaseOrders_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PurchaseOrderItems]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[PurchaseOrderItems]([ItemId] INT IDENTITY(1,1) NOT NULL,[PurchaseOrderId] INT NOT NULL,[PartId] INT NOT NULL,[QuantityOrdered] INT NOT NULL,[QuantityReceived] INT NOT NULL DEFAULT 0,[UnitPrice] DECIMAL(18,2) NOT NULL,[LineTotal] DECIMAL(18,2) NOT NULL,[DiscountPercent] DECIMAL(5,2) NOT NULL DEFAULT 0,[Notes] NVARCHAR(500) NULL,[ReceivedDate] DATE NULL,[Status] NVARCHAR(50) NULL,CONSTRAINT [PK_PurchaseOrderItems] PRIMARY KEY CLUSTERED ([ItemId] ASC),CONSTRAINT [FK_PurchaseOrderItems_PO] FOREIGN KEY([PurchaseOrderId]) REFERENCES [dbo].[PurchaseOrders]([PurchaseOrderId]),CONSTRAINT [FK_PurchaseOrderItems_Parts] FOREIGN KEY([PartId]) REFERENCES [dbo].[SpareParts]([PartId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[InventoryTransactions]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[InventoryTransactions]([TransactionId] INT IDENTITY(1,1) NOT NULL,[PartId] INT NOT NULL,[TransactionType] NVARCHAR(50) NOT NULL,[Quantity] INT NOT NULL,[UnitCost] DECIMAL(18,2) NOT NULL DEFAULT 0,[TotalCost] DECIMAL(18,2) NOT NULL DEFAULT 0,[TransactionDate] DATETIME NOT NULL DEFAULT GETDATE(),[ReferenceNumber] NVARCHAR(100) NULL,[ReferenceType] NVARCHAR(50) NULL,[PerformedByUserId] INT NOT NULL,[Notes] NVARCHAR(500) NULL,[QuantityBefore] INT NOT NULL DEFAULT 0,[QuantityAfter] INT NOT NULL DEFAULT 0,[WarehouseId] INT NOT NULL,CONSTRAINT [PK_InventoryTransactions] PRIMARY KEY CLUSTERED ([TransactionId] ASC),CONSTRAINT [FK_InventoryTransactions_Parts] FOREIGN KEY([PartId]) REFERENCES [dbo].[SpareParts]([PartId]),CONSTRAINT [FK_InventoryTransactions_Warehouses] FOREIGN KEY([WarehouseId]) REFERENCES [dbo].[Warehouses]([WarehouseId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[StockAdjustments]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[StockAdjustments]([AdjustmentId] INT IDENTITY(1,1) NOT NULL,[AdjustmentNumber] NVARCHAR(50) NOT NULL,[PartId] INT NOT NULL,[AdjustmentType] NVARCHAR(50) NOT NULL,[Reason] NVARCHAR(100) NOT NULL,[QuantityBefore] INT NOT NULL,[AdjustmentQuantity] INT NOT NULL,[QuantityAfter] INT NOT NULL,[CostImpact] DECIMAL(18,2) NOT NULL DEFAULT 0,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Pending',[AdjustedByUserId] INT NOT NULL,[ApprovedByUserId] INT NULL,[AdjustmentDate] DATETIME NOT NULL DEFAULT GETDATE(),[ApprovalDate] DATETIME NULL,[Notes] NVARCHAR(1000) NULL,[WarehouseId] INT NOT NULL,CONSTRAINT [PK_StockAdjustments] PRIMARY KEY CLUSTERED ([AdjustmentId] ASC),CONSTRAINT [FK_StockAdjustments_Parts] FOREIGN KEY([PartId]) REFERENCES [dbo].[SpareParts]([PartId]))
END
GO

-- Fuel Tables
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[FuelTanks]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[FuelTanks]([TankId] INT IDENTITY(1,1) NOT NULL,[TankNumber] NVARCHAR(50) NOT NULL,[Name] NVARCHAR(100) NOT NULL,[FuelType] NVARCHAR(50) NOT NULL,[TotalCapacity] DECIMAL(18,2) NOT NULL,[CurrentLevel] DECIMAL(18,2) NOT NULL DEFAULT 0,[MinimumLevel] DECIMAL(18,2) NOT NULL DEFAULT 0,[MaximumFillLevel] DECIMAL(18,2) NOT NULL,[UnitOfMeasure] NVARCHAR(30) NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Active',[Location] NVARCHAR(100) NULL,[InstallationDate] DATE NULL,[LastInspectionDate] DATE NULL,[NextInspectionDate] DATE NULL,[Material] NVARCHAR(50) NULL,[IsDoubleWalled] BIT NOT NULL DEFAULT 0,[HasLevelSensor] BIT NOT NULL DEFAULT 0,[HasTemperatureSensor] BIT NOT NULL DEFAULT 0,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_FuelTanks] PRIMARY KEY CLUSTERED ([TankId] ASC),CONSTRAINT [FK_FuelTanks_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[FuelContracts]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[FuelContracts]([ContractId] INT IDENTITY(1,1) NOT NULL,[ContractNumber] NVARCHAR(50) NOT NULL,[Title] NVARCHAR(200) NOT NULL,[VendorId] INT NOT NULL,[FuelType] NVARCHAR(50) NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Active',[StartDate] DATE NOT NULL,[EndDate] DATE NOT NULL,[ContractedVolume] DECIMAL(18,2) NOT NULL DEFAULT 0,[DeliveredVolume] DECIMAL(18,2) NOT NULL DEFAULT 0,[PricePerUnit] DECIMAL(18,4) NOT NULL,[PricingModel] NVARCHAR(50) NULL,[MinimumTakeOrPay] DECIMAL(18,2) NULL,[ContractValue] DECIMAL(18,2) NOT NULL DEFAULT 0,[DeliveryFrequency] NVARCHAR(50) NULL,[DeliveryPoint] NVARCHAR(100) NULL,[TermsAndConditions] NVARCHAR(2000) NULL,[AutoRenewal] BIT NOT NULL DEFAULT 0,[NoticePeriodDays] INT NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_FuelContracts] PRIMARY KEY CLUSTERED ([ContractId] ASC),CONSTRAINT [FK_FuelContracts_Vendors] FOREIGN KEY([VendorId]) REFERENCES [dbo].[Vendors]([VendorId]),CONSTRAINT [FK_FuelContracts_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[FuelDeliveries]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[FuelDeliveries]([DeliveryId] INT IDENTITY(1,1) NOT NULL,[DeliveryNumber] NVARCHAR(50) NOT NULL,[FuelContractId] INT NOT NULL,[TankId] INT NOT NULL,[QuantityDelivered] DECIMAL(18,2) NOT NULL,[UnitOfMeasure] NVARCHAR(30) NULL,[DeliveryDate] DATETIME NOT NULL,[ScheduledDate] DATETIME NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Scheduled',[UnitPrice] DECIMAL(18,4) NOT NULL DEFAULT 0,[TotalCost] DECIMAL(18,2) NOT NULL DEFAULT 0,[CarrierName] NVARCHAR(100) NULL,[VehicleNumber] NVARCHAR(50) NULL,[DriverName] NVARCHAR(50) NULL,[BillOfLading] NVARCHAR(100) NULL,[TemperatureAtDelivery] DECIMAL(5,2) NULL,[SpecificGravity] DECIMAL(6,4) NULL,[QualityApproved] BIT NOT NULL DEFAULT 0,[TankLevelBefore] DECIMAL(18,2) NULL,[TankLevelAfter] DECIMAL(18,2) NULL,[ReceivedByUserId] INT NOT NULL,[Notes] NVARCHAR(1000) NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_FuelDeliveries] PRIMARY KEY CLUSTERED ([DeliveryId] ASC),CONSTRAINT [FK_FuelDeliveries_Contracts] FOREIGN KEY([FuelContractId]) REFERENCES [dbo].[FuelContracts]([ContractId]),CONSTRAINT [FK_FuelDeliveries_Tanks] FOREIGN KEY([TankId]) REFERENCES [dbo].[FuelTanks]([TankId]),CONSTRAINT [FK_FuelDeliveries_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[FuelConsumptions]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[FuelConsumptions]([ConsumptionId] INT IDENTITY(1,1) NOT NULL,[TankId] INT NOT NULL,[PlantId] INT NOT NULL,[ConsumptionDate] DATE NOT NULL,[QuantityConsumed] DECIMAL(18,2) NOT NULL,[UnitOfMeasure] NVARCHAR(30) NULL,[EnergyOutput] DECIMAL(18,2) NULL,[EfficiencyRate] DECIMAL(8,4) NULL,[HeatRate] DECIMAL(10,2) NULL,[Cost] DECIMAL(18,2) NOT NULL DEFAULT 0,[RunningHours] DECIMAL(8,2) NOT NULL DEFAULT 0,[LoadFactor] DECIMAL(5,2) NULL,[Notes] NVARCHAR(500) NULL,[RecordedByUserId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_FuelConsumptions] PRIMARY KEY CLUSTERED ([ConsumptionId] ASC),CONSTRAINT [FK_FuelConsumptions_Tanks] FOREIGN KEY([TankId]) REFERENCES [dbo].[FuelTanks]([TankId]),CONSTRAINT [FK_FuelConsumptions_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[FuelQualityTests]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[FuelQualityTests]([TestId] INT IDENTITY(1,1) NOT NULL,[TestNumber] NVARCHAR(50) NOT NULL,[DeliveryId] INT NULL,[TankId] INT NOT NULL,[TestDate] DATETIME NOT NULL,[Status] NVARCHAR(50) NOT NULL DEFAULT 'Pending',[CalorificValue] DECIMAL(10,2) NULL,[SulphurContent] DECIMAL(6,4) NULL,[AshContent] DECIMAL(6,4) NULL,[MoistureContent] DECIMAL(6,4) NULL,[Viscosity] DECIMAL(10,4) NULL,[FlashPoint] DECIMAL(8,2) NULL,[Density] DECIMAL(8,4) NULL,[PourPoint] DECIMAL(8,2) NULL,[Passed] BIT NOT NULL DEFAULT 0,[ResultsSummary] NVARCHAR(2000) NULL,[NonConformances] NVARCHAR(1000) NULL,[TestedByUserId] INT NOT NULL,[LabName] NVARCHAR(100) NULL,[SampleNumber] NVARCHAR(50) NULL,[PlantId] INT NOT NULL,[CreatedDate] DATETIME NOT NULL DEFAULT GETDATE(),CONSTRAINT [PK_FuelQualityTests] PRIMARY KEY CLUSTERED ([TestId] ASC),CONSTRAINT [FK_FuelQualityTests_Tanks] FOREIGN KEY([TankId]) REFERENCES [dbo].[FuelTanks]([TankId]),CONSTRAINT [FK_FuelQualityTests_Plants] FOREIGN KEY([PlantId]) REFERENCES [dbo].[Plants]([PlantId]))
END
GO

PRINT 'Inventory and Fuel tables created successfully.'
GO
