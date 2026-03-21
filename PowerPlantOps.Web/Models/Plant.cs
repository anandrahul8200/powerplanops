using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models
{
    [Table("Plants")]
    public class Plant
    {
        [Key]
        public int PlantId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Plant Name")]
        public string PlantName { get; set; }

        [StringLength(200)]
        public string Location { get; set; }

        [Display(Name = "Plant Type")]
        [StringLength(50)]
        public string PlantType { get; set; } // Coal, Gas, Nuclear, Hydro

        [Display(Name = "Capacity (MW)")]
        public decimal CapacityMW { get; set; }

        [Display(Name = "Commissioned Date")]
        [DataType(DataType.Date)]
        public DateTime CommissionedDate { get; set; }

        [StringLength(20)]
        public string Status { get; set; } // Online, Offline, Maintenance

        [Display(Name = "Last Inspection")]
        [DataType(DataType.Date)]
        public DateTime? LastInspectionDate { get; set; }

        [StringLength(100)]
        [Display(Name = "Plant Manager")]
        public string PlantManager { get; set; }

        [StringLength(500)]
        public string Notes { get; set; }

        // Navigation properties
        public virtual ICollection<Equipment> Equipment { get; set; }
        public virtual ICollection<GenerationLog> GenerationLogs { get; set; }
        public virtual ICollection<EmissionsRecord> EmissionsRecords { get; set; }
    }
}
