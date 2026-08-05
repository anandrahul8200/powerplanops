using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Analytics
{
    [Table("PerformanceMetrics")]
    public class PerformanceMetric
    {
        [Key]
        public int MetricId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Metric Code")]
        public string MetricCode { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Metric Name")]
        public string Name { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Display(Name = "Measurement Date")]
        [DataType(DataType.Date)]
        public DateTime MeasurementDate { get; set; }

        [Display(Name = "Value")]
        public decimal Value { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit")]
        public string Unit { get; set; }

        [Display(Name = "Target Value")]
        public decimal? TargetValue { get; set; }

        [Display(Name = "Previous Value")]
        public decimal? PreviousValue { get; set; }

        [Display(Name = "Variance (%)")]
        public decimal? VariancePercent { get; set; }

        [StringLength(50)]
        [Display(Name = "Trend")]
        public string Trend { get; set; }

        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public PerformanceMetric()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
