using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Fuel
{
    [Table("FuelQualityTests")]
    public class FuelQualityTest
    {
        [Key]
        public int TestId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Test Number")]
        public string TestNumber { get; set; }

        public int? DeliveryId { get; set; }

        public int TankId { get; set; }

        [Required]
        [Display(Name = "Test Date")]
        [DataType(DataType.DateTime)]
        public DateTime TestDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Calorific Value (BTU)")]
        public decimal? CalorificValue { get; set; }

        [Display(Name = "Sulphur Content (%)")]
        public decimal? SulphurContent { get; set; }

        [Display(Name = "Ash Content (%)")]
        public decimal? AshContent { get; set; }

        [Display(Name = "Moisture Content (%)")]
        public decimal? MoistureContent { get; set; }

        [Display(Name = "Viscosity")]
        public decimal? Viscosity { get; set; }

        [Display(Name = "Flash Point")]
        public decimal? FlashPoint { get; set; }

        [Display(Name = "Density")]
        public decimal? Density { get; set; }

        [Display(Name = "Pour Point")]
        public decimal? PourPoint { get; set; }

        [Display(Name = "Pass/Fail")]
        public bool Passed { get; set; }

        [StringLength(2000)]
        [Display(Name = "Test Results Summary")]
        public string ResultsSummary { get; set; }

        [StringLength(1000)]
        [Display(Name = "Non-Conformances")]
        public string NonConformances { get; set; }

        [Display(Name = "Tested By")]
        public int TestedByUserId { get; set; }

        [StringLength(100)]
        [Display(Name = "Lab Name")]
        public string LabName { get; set; }

        [StringLength(50)]
        [Display(Name = "Sample Number")]
        public string SampleNumber { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("DeliveryId")]
        public virtual FuelDelivery Delivery { get; set; }

        [ForeignKey("TankId")]
        public virtual FuelTank FuelTank { get; set; }

        [ForeignKey("TestedByUserId")]
        public virtual User TestedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public FuelQualityTest()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
