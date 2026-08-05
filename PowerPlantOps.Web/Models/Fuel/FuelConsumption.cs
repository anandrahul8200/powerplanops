using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Fuel
{
    [Table("FuelConsumptions")]
    public class FuelConsumption
    {
        [Key]
        public int ConsumptionId { get; set; }

        [Required]
        public int TankId { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [Display(Name = "Consumption Date")]
        [DataType(DataType.Date)]
        public DateTime ConsumptionDate { get; set; }

        [Required]
        [Display(Name = "Quantity Consumed")]
        public decimal QuantityConsumed { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Display(Name = "Energy Output (MWh)")]
        public decimal? EnergyOutput { get; set; }

        [Display(Name = "Efficiency Rate")]
        public decimal? EfficiencyRate { get; set; }

        [Display(Name = "Heat Rate (BTU/kWh)")]
        public decimal? HeatRate { get; set; }

        [Display(Name = "Cost")]
        [DataType(DataType.Currency)]
        public decimal Cost { get; set; }

        [Display(Name = "Running Hours")]
        public decimal RunningHours { get; set; }

        [Display(Name = "Load Factor (%)")]
        public decimal? LoadFactor { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Recorded By")]
        public int RecordedByUserId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("TankId")]
        public virtual FuelTank FuelTank { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("RecordedByUserId")]
        public virtual User RecordedBy { get; set; }

        public FuelConsumption()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
