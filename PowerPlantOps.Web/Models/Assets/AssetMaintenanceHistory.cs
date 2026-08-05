using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Assets
{
    [Table("AssetMaintenanceHistory")]
    public class AssetMaintenanceHistory
    {
        [Key]
        public int HistoryId { get; set; }

        [Required]
        public int AssetId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Maintenance Type")]
        public string MaintenanceType { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [Display(Name = "Date Performed")]
        [DataType(DataType.DateTime)]
        public DateTime DatePerformed { get; set; }

        [Display(Name = "Cost")]
        [DataType(DataType.Currency)]
        public decimal? Cost { get; set; }

        [Display(Name = "Duration (Hours)")]
        public decimal? DurationHours { get; set; }

        [Display(Name = "Performed By")]
        public int? PerformedByUserId { get; set; }

        [StringLength(100)]
        [Display(Name = "Vendor")]
        public string Vendor { get; set; }

        [StringLength(50)]
        [Display(Name = "Work Order Number")]
        public string WorkOrderNumber { get; set; }

        [StringLength(50)]
        [Display(Name = "Condition Before")]
        public string ConditionBefore { get; set; }

        [StringLength(50)]
        [Display(Name = "Condition After")]
        public string ConditionAfter { get; set; }

        [StringLength(1000)]
        [Display(Name = "Parts Used")]
        public string PartsUsed { get; set; }

        [StringLength(2000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("AssetId")]
        public virtual Asset Asset { get; set; }

        [ForeignKey("PerformedByUserId")]
        public virtual User PerformedBy { get; set; }

        public AssetMaintenanceHistory()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
