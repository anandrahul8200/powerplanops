using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Financial
{
    [Table("BudgetLineItems")]
    public class BudgetLineItem
    {
        [Key]
        public int LineItemId { get; set; }

        [Required]
        public int BudgetId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Line Item Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [Display(Name = "Budgeted Amount")]
        [DataType(DataType.Currency)]
        public decimal BudgetedAmount { get; set; }

        [Display(Name = "Actual Amount")]
        [DataType(DataType.Currency)]
        public decimal ActualAmount { get; set; }

        [Display(Name = "Variance")]
        [DataType(DataType.Currency)]
        public decimal Variance { get; set; }

        [StringLength(50)]
        [Display(Name = "GL Account")]
        public string GLAccount { get; set; }

        [StringLength(50)]
        [Display(Name = "Cost Center")]
        public string CostCenter { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [ForeignKey("BudgetId")]
        public virtual Budget Budget { get; set; }
    }
}
