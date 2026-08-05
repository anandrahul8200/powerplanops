using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Inventory
{
    [Table("InventoryTransactions")]
    public class InventoryTransaction
    {
        [Key]
        public int TransactionId { get; set; }

        [Required]
        public int PartId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Transaction Type")]
        public string TransactionType { get; set; }

        [Required]
        [Display(Name = "Quantity")]
        public int Quantity { get; set; }

        [Display(Name = "Unit Cost")]
        [DataType(DataType.Currency)]
        public decimal UnitCost { get; set; }

        [Display(Name = "Total Cost")]
        [DataType(DataType.Currency)]
        public decimal TotalCost { get; set; }

        [Required]
        [Display(Name = "Transaction Date")]
        [DataType(DataType.DateTime)]
        public DateTime TransactionDate { get; set; }

        [StringLength(100)]
        [Display(Name = "Reference Number")]
        public string ReferenceNumber { get; set; }

        [StringLength(50)]
        [Display(Name = "Reference Type")]
        public string ReferenceType { get; set; }

        [Display(Name = "Performed By")]
        public int PerformedByUserId { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Quantity Before")]
        public int QuantityBefore { get; set; }

        [Display(Name = "Quantity After")]
        public int QuantityAfter { get; set; }

        public int WarehouseId { get; set; }

        [ForeignKey("PartId")]
        public virtual SparePart SparePart { get; set; }

        [ForeignKey("PerformedByUserId")]
        public virtual User PerformedBy { get; set; }

        [ForeignKey("WarehouseId")]
        public virtual Warehouse Warehouse { get; set; }

        public InventoryTransaction()
        {
            TransactionDate = DateTime.Now;
        }
    }
}
