using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Environmental
{
    [Table("WaterUsage")]
    public class WaterUsage
    {
        [Key]
        public int UsageId { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [Display(Name = "Usage Date")]
        [DataType(DataType.Date)]
        public DateTime UsageDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Water Source")]
        public string WaterSource { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Usage Type")]
        public string UsageType { get; set; }

        [Required]
        [Display(Name = "Volume (m³)")]
        public decimal Volume { get; set; }

        [Display(Name = "Cost")]
        [DataType(DataType.Currency)]
        public decimal? Cost { get; set; }

        [Display(Name = "Temperature In (°C)")]
        public decimal? TemperatureIn { get; set; }

        [Display(Name = "Temperature Out (°C)")]
        public decimal? TemperatureOut { get; set; }

        [Display(Name = "pH Level")]
        public decimal? PHLevel { get; set; }

        [Display(Name = "Discharge Volume (m³)")]
        public decimal? DischargeVolume { get; set; }

        [StringLength(50)]
        [Display(Name = "Discharge Quality")]
        public string DischargeQuality { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Recorded By")]
        public int RecordedByUserId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("RecordedByUserId")]
        public virtual User RecordedBy { get; set; }

        public WaterUsage()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
