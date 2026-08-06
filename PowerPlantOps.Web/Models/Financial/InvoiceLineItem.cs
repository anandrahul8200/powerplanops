using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Financial
{
    [Table("InvoiceLineItems")]
    public class InvoiceLineItem
    {
        [Key]
        public int LineItemId { get; set; }

        [Required]
        public int InvoiceId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [Display(Name = "Quantity")]
        public decimal Quantity { get; set; }

        [Required]
        [Display(Name = "Unit Price")]
        [DataType(DataType.Currency)]
        public decimal UnitPrice { get; set; }

        [Display(Name = "Discount (%)")]
        public decimal DiscountPercent { get; set; }

        [Display(Name = "Tax Rate (%)")]
        public decimal TaxRate { get; set; }

        [Display(Name = "Line Total")]
        [DataType(DataType.Currency)]
        public decimal LineTotal { get; set; }

        [StringLength(50)]
        [Display(Name = "Cost Code")]
        public string CostCode { get; set; }

        [StringLength(50)]
        [Display(Name = "GL Account")]
        public string GLAccount { get; set; }

        [Display(Name = "Sort Order")]
        public int SortOrder { get; set; }

        [ForeignKey("InvoiceId")]
        public virtual Invoice Invoice { get; set; }
    }
}
