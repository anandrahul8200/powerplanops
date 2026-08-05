using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Inventory
{
    [Table("PurchaseOrderItems")]
    public class PurchaseOrderItem
    {
        [Key]
        public int ItemId { get; set; }

        [Required]
        public int PurchaseOrderId { get; set; }

        [Required]
        public int PartId { get; set; }

        [Required]
        [Display(Name = "Quantity Ordered")]
        public int QuantityOrdered { get; set; }

        [Display(Name = "Quantity Received")]
        public int QuantityReceived { get; set; }

        [Required]
        [Display(Name = "Unit Price")]
        [DataType(DataType.Currency)]
        public decimal UnitPrice { get; set; }

        [Display(Name = "Line Total")]
        [DataType(DataType.Currency)]
        public decimal LineTotal { get; set; }

        [Display(Name = "Discount Percent")]
        public decimal DiscountPercent { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Received Date")]
        [DataType(DataType.Date)]
        public DateTime? ReceivedDate { get; set; }

        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [ForeignKey("PurchaseOrderId")]
        public virtual PurchaseOrder PurchaseOrder { get; set; }

        [ForeignKey("PartId")]
        public virtual SparePart SparePart { get; set; }
    }
}
