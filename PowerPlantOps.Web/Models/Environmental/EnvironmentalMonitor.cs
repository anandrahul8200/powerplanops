using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Environmental
{
    [Table("EnvironmentalMonitors")]
    public class EnvironmentalMonitor
    {
        [Key]
        public int MonitorId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Monitor Code")]
        public string MonitorCode { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Monitor Name")]
        public string Name { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Monitor Type")]
        public string MonitorType { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Parameter Measured")]
        public string ParameterMeasured { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [StringLength(100)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Regulatory Limit")]
        public decimal? RegulatoryLimit { get; set; }

        [Display(Name = "Warning Threshold")]
        public decimal? WarningThreshold { get; set; }

        [Display(Name = "Critical Threshold")]
        public decimal? CriticalThreshold { get; set; }

        [Display(Name = "Current Reading")]
        public decimal? CurrentReading { get; set; }

        [Display(Name = "Last Reading Date")]
        [DataType(DataType.DateTime)]
        public DateTime? LastReadingDate { get; set; }

        [Display(Name = "Reading Frequency (Minutes)")]
        public int ReadingFrequencyMinutes { get; set; }

        [Display(Name = "Installation Date")]
        [DataType(DataType.Date)]
        public DateTime? InstallationDate { get; set; }

        [Display(Name = "Last Calibration Date")]
        [DataType(DataType.Date)]
        public DateTime? LastCalibrationDate { get; set; }

        [Display(Name = "Next Calibration Date")]
        [DataType(DataType.Date)]
        public DateTime? NextCalibrationDate { get; set; }

        [StringLength(100)]
        [Display(Name = "Manufacturer")]
        public string Manufacturer { get; set; }

        [StringLength(50)]
        [Display(Name = "Model")]
        public string Model { get; set; }

        [StringLength(50)]
        [Display(Name = "Serial Number")]
        public string SerialNumber { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<EnvironmentalReading> Readings { get; set; }

        public EnvironmentalMonitor()
        {
            Readings = new HashSet<EnvironmentalReading>();
            CreatedDate = DateTime.Now;
        }
    }
}
