using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Fuel
{
    [Table("FuelTanks")]
    public class FuelTank
    {
        [Key]
        public int TankId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Tank Number")]
        public string TankNumber { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Tank Name")]
        public string Name { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Fuel Type")]
        public string FuelType { get; set; }

        [Required]
        [Display(Name = "Total Capacity")]
        public decimal TotalCapacity { get; set; }

        [Display(Name = "Current Level")]
        public decimal CurrentLevel { get; set; }

        [Display(Name = "Minimum Level")]
        public decimal MinimumLevel { get; set; }

        [Display(Name = "Maximum Fill Level")]
        public decimal MaximumFillLevel { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(100)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [Display(Name = "Installation Date")]
        [DataType(DataType.Date)]
        public DateTime? InstallationDate { get; set; }

        [Display(Name = "Last Inspection Date")]
        [DataType(DataType.Date)]
        public DateTime? LastInspectionDate { get; set; }

        [Display(Name = "Next Inspection Date")]
        [DataType(DataType.Date)]
        public DateTime? NextInspectionDate { get; set; }

        [StringLength(50)]
        [Display(Name = "Material")]
        public string Material { get; set; }

        [Display(Name = "Is Double Walled")]
        public bool IsDoubleWalled { get; set; }

        [Display(Name = "Has Level Sensor")]
        public bool HasLevelSensor { get; set; }

        [Display(Name = "Has Temperature Sensor")]
        public bool HasTemperatureSensor { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<FuelDelivery> Deliveries { get; set; }
        public virtual ICollection<FuelConsumption> ConsumptionRecords { get; set; }

        public FuelTank()
        {
            Deliveries = new HashSet<FuelDelivery>();
            ConsumptionRecords = new HashSet<FuelConsumption>();
            CreatedDate = DateTime.Now;
        }
    }
}
