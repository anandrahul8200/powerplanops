using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models
{
    [Table("EmissionsRecords")]
    public class EmissionsRecord
    {
        [Key]
        public int RecordId { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [Display(Name = "Record Date")]
        [DataType(DataType.Date)]
        public DateTime RecordDate { get; set; }

        [Display(Name = "CO2 (tons)")]
        public decimal CO2Tons { get; set; }

        [Display(Name = "NOx (lbs)")]
        public decimal NOxLbs { get; set; }

        [Display(Name = "SO2 (lbs)")]
        public decimal SO2Lbs { get; set; }

        [Display(Name = "Particulate Matter (lbs)")]
        public decimal? ParticulateMatterLbs { get; set; }

        [Display(Name = "Mercury (lbs)")]
        public decimal? MercuryLbs { get; set; }

        [Display(Name = "Compliance Status")]
        [StringLength(20)]
        public string ComplianceStatus { get; set; } // Compliant, Warning, Violation

        [StringLength(500)]
        public string Notes { get; set; }

        // Navigation property
        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }
    }
}
