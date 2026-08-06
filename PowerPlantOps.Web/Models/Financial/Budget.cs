using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Financial
{
    [Table("Budgets")]
    public class Budget
    {
        [Key]
        public int BudgetId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Budget Code")]
        public string BudgetCode { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Budget Name")]
        public string Name { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Budget Type")]
        public string BudgetType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [Display(Name = "Fiscal Year")]
        public int FiscalYear { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.Date)]
        public DateTime StartDate { get; set; }

        [Display(Name = "End Date")]
        [DataType(DataType.Date)]
        public DateTime EndDate { get; set; }

        [Display(Name = "Total Budget Amount")]
        [DataType(DataType.Currency)]
        public decimal TotalBudgetAmount { get; set; }

        [Display(Name = "Allocated Amount")]
        [DataType(DataType.Currency)]
        public decimal AllocatedAmount { get; set; }

        [Display(Name = "Spent Amount")]
        [DataType(DataType.Currency)]
        public decimal SpentAmount { get; set; }

        [Display(Name = "Remaining Amount")]
        [DataType(DataType.Currency)]
        public decimal RemainingAmount { get; set; }

        [Display(Name = "Variance (%)")]
        public decimal VariancePercent { get; set; }

        public int PlantId { get; set; }

        public int? DepartmentId { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        [StringLength(2000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        public virtual ICollection<BudgetLineItem> LineItems { get; set; }

        public Budget()
        {
            LineItems = new HashSet<BudgetLineItem>();
            CreatedDate = DateTime.Now;
        }
    }
}
