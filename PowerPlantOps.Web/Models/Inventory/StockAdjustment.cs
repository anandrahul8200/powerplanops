using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Inventory
{
    [Table("StockAdjustments")]
    public class StockAdjustment
    {
        [Key]
        public int AdjustmentId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Adjustment Number")]
        public string AdjustmentNumber { get; set; }

        [Required]
        public int PartId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Adjustment Type")]
        public string AdjustmentType { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Reason")]
        public string Reason { get; set; }

        [Display(Name = "Quantity Before")]
        public int QuantityBefore { get; set; }

        [Display(Name = "Adjustment Quantity")]
        public int AdjustmentQuantity { get; set; }

        [Display(Name = "Quantity After")]
        public int QuantityAfter { get; set; }

        [Display(Name = "Cost Impact")]
        [DataType(DataType.Currency)]
        public decimal CostImpact { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Adjusted By")]
        public int AdjustedByUserId { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        [Display(Name = "Adjustment Date")]
        [DataType(DataType.DateTime)]
        public DateTime AdjustmentDate { get; set; }

        [Display(Name = "Approval Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ApprovalDate { get; set; }

        [StringLength(1000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        public int WarehouseId { get; set; }

        [ForeignKey("PartId")]
        public virtual SparePart SparePart { get; set; }

        [ForeignKey("AdjustedByUserId")]
        public virtual User AdjustedBy { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        [ForeignKey("WarehouseId")]
        public virtual Warehouse Warehouse { get; set; }

        public StockAdjustment()
        {
            AdjustmentDate = DateTime.Now;
        }
    }
}
