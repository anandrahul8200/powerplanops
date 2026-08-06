using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Vendors
{
    [Table("VendorPerformances")]
    public class VendorPerformance
    {
        [Key]
        public int PerformanceId { get; set; }

        [Required]
        public int VendorId { get; set; }

        [Required]
        [Display(Name = "Evaluation Date")]
        [DataType(DataType.Date)]
        public DateTime EvaluationDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Evaluation Period")]
        public string EvaluationPeriod { get; set; }

        [Display(Name = "Quality Score")]
        public decimal QualityScore { get; set; }

        [Display(Name = "Delivery Score")]
        public decimal DeliveryScore { get; set; }

        [Display(Name = "Price Score")]
        public decimal PriceScore { get; set; }

        [Display(Name = "Service Score")]
        public decimal ServiceScore { get; set; }

        [Display(Name = "Overall Score")]
        public decimal OverallScore { get; set; }

        [StringLength(50)]
        [Display(Name = "Rating")]
        public string Rating { get; set; }

        [Display(Name = "On-Time Delivery Rate (%)")]
        public decimal OnTimeDeliveryRate { get; set; }

        [Display(Name = "Defect Rate (%)")]
        public decimal DefectRate { get; set; }

        [Display(Name = "Response Time (Hours)")]
        public decimal? ResponseTimeHours { get; set; }

        [StringLength(2000)]
        [Display(Name = "Comments")]
        public string Comments { get; set; }

        [StringLength(2000)]
        [Display(Name = "Improvement Actions")]
        public string ImprovementActions { get; set; }

        [Display(Name = "Evaluated By")]
        public int EvaluatedByUserId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("VendorId")]
        public virtual Vendor Vendor { get; set; }

        [ForeignKey("EvaluatedByUserId")]
        public virtual User EvaluatedBy { get; set; }

        public VendorPerformance()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
