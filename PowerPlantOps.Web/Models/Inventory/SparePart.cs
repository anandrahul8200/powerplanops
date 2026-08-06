using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Inventory
{
    [Table("SpareParts")]
    public class SparePart
    {
        [Key]
        public int PartId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Part Number")]
        public string PartNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Part Name")]
        public string Name { get; set; }

        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [StringLength(100)]
        [Display(Name = "Sub-Category")]
        public string SubCategory { get; set; }

        [Required]
        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Display(Name = "Unit Cost")]
        [DataType(DataType.Currency)]
        public decimal UnitCost { get; set; }

        [Display(Name = "Quantity on Hand")]
        public int QuantityOnHand { get; set; }

        [Display(Name = "Minimum Stock Level")]
        public int MinimumStockLevel { get; set; }

        [Display(Name = "Maximum Stock Level")]
        public int MaximumStockLevel { get; set; }

        [Display(Name = "Reorder Point")]
        public int ReorderPoint { get; set; }

        [Display(Name = "Reorder Quantity")]
        public int ReorderQuantity { get; set; }

        [Display(Name = "Lead Time (Days)")]
        public int LeadTimeDays { get; set; }

        [StringLength(100)]
        [Display(Name = "Manufacturer")]
        public string Manufacturer { get; set; }

        [StringLength(50)]
        [Display(Name = "Manufacturer Part Number")]
        public string ManufacturerPartNumber { get; set; }

        [StringLength(100)]
        [Display(Name = "Preferred Vendor")]
        public string PreferredVendor { get; set; }

        public int? PreferredVendorId { get; set; }

        [StringLength(100)]
        [Display(Name = "Storage Location")]
        public string StorageLocation { get; set; }

        [StringLength(50)]
        [Display(Name = "Bin Number")]
        public string BinNumber { get; set; }

        [Display(Name = "Is Critical")]
        public bool IsCritical { get; set; }

        [Display(Name = "Is Active")]
        public bool IsActive { get; set; }

        [StringLength(50)]
        [Display(Name = "ABC Classification")]
        public string ABCClassification { get; set; }

        [Display(Name = "Last Purchase Date")]
        [DataType(DataType.Date)]
        public DateTime? LastPurchaseDate { get; set; }

        [Display(Name = "Last Used Date")]
        [DataType(DataType.Date)]
        public DateTime? LastUsedDate { get; set; }

        [Display(Name = "Shelf Life (Days)")]
        public int? ShelfLifeDays { get; set; }

        [Display(Name = "Weight (kg)")]
        public decimal? WeightKg { get; set; }

        public int WarehouseId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        [ForeignKey("WarehouseId")]
        public virtual Warehouse Warehouse { get; set; }

        public virtual ICollection<InventoryTransaction> Transactions { get; set; }
        public virtual ICollection<PurchaseOrderItem> PurchaseOrderItems { get; set; }

        public SparePart()
        {
            Transactions = new HashSet<InventoryTransaction>();
            PurchaseOrderItems = new HashSet<PurchaseOrderItem>();
            IsActive = true;
            CreatedDate = DateTime.Now;
        }
    }
}
