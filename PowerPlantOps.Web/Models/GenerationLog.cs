using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models
{
    [Table("GenerationLogs")]
    public class GenerationLog
    {
        [Key]
        public int LogId { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [Display(Name = "Timestamp")]
        public DateTime Timestamp { get; set; }

        [Display(Name = "Output (MW)")]
        public decimal OutputMW { get; set; }

        [Display(Name = "Efficiency (%)")]
        public decimal Efficiency { get; set; }

        [Display(Name = "Fuel Consumption (tons/hr)")]
        public decimal? FuelConsumptionRate { get; set; }

        [Display(Name = "Ambient Temp (°C)")]
        public decimal? AmbientTemperature { get; set; }

        [Display(Name = "Steam Pressure (PSI)")]
        public decimal? SteamPressure { get; set; }

        // Navigation property
        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }
    }
}
