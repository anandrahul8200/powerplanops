using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Environmental
{
    [Table("EnvironmentalReadings")]
    public class EnvironmentalReading
    {
        [Key]
        public int ReadingId { get; set; }

        [Required]
        public int MonitorId { get; set; }

        [Required]
        [Display(Name = "Reading Value")]
        public decimal Value { get; set; }

        [Required]
        [Display(Name = "Reading Timestamp")]
        [DataType(DataType.DateTime)]
        public DateTime Timestamp { get; set; }

        [StringLength(50)]
        [Display(Name = "Quality Status")]
        public string QualityStatus { get; set; }

        [Display(Name = "Is Above Limit")]
        public bool IsAboveLimit { get; set; }

        [Display(Name = "Is Above Warning")]
        public bool IsAboveWarning { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Temperature")]
        public decimal? Temperature { get; set; }

        [Display(Name = "Humidity")]
        public decimal? Humidity { get; set; }

        [Display(Name = "Wind Speed")]
        public decimal? WindSpeed { get; set; }

        [StringLength(50)]
        [Display(Name = "Wind Direction")]
        public string WindDirection { get; set; }

        [ForeignKey("MonitorId")]
        public virtual EnvironmentalMonitor Monitor { get; set; }
    }
}
