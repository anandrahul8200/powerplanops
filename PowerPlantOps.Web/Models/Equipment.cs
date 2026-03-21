using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models
{
    [Table("Equipment")]
    public class Equipment
    {
        [Key]
        public int EquipmentId { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Equipment Name")]
        public string EquipmentName { get; set; }

        [StringLength(50)]
        [Display(Name = "Equipment Type")]
        public string EquipmentType { get; set; } // Turbine, Generator, Transformer, Boiler, Pump

        [StringLength(50)]
        [Display(Name = "Serial Number")]
        public string SerialNumber { get; set; }

        [StringLength(100)]
        public string Manufacturer { get; set; }

        [Display(Name = "Install Date")]
        [DataType(DataType.Date)]
        public DateTime InstallDate { get; set; }

        [StringLength(20)]
        public string Status { get; set; } // Running, Stopped, Warning, Critical

        [Display(Name = "Operating Hours")]
        public int OperatingHours { get; set; }

        [Display(Name = "Last Maintenance")]
        [DataType(DataType.Date)]
        public DateTime? LastMaintenanceDate { get; set; }

        [Display(Name = "Next Scheduled Maintenance")]
        [DataType(DataType.Date)]
        public DateTime? NextMaintenanceDate { get; set; }

        [StringLength(500)]
        public string Notes { get; set; }

        // Navigation properties
        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }
        public virtual ICollection<MaintenanceOrder> MaintenanceOrders { get; set; }
    }
}
