using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Fuel
{
    [Table("FuelDeliveries")]
    public class FuelDelivery
    {
        [Key]
        public int DeliveryId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Delivery Number")]
        public string DeliveryNumber { get; set; }

        [Required]
        public int FuelContractId { get; set; }

        [Required]
        public int TankId { get; set; }

        [Required]
        [Display(Name = "Quantity Delivered")]
        public decimal QuantityDelivered { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Required]
        [Display(Name = "Delivery Date")]
        [DataType(DataType.DateTime)]
        public DateTime DeliveryDate { get; set; }

        [Display(Name = "Scheduled Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ScheduledDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Unit Price")]
        [DataType(DataType.Currency)]
        public decimal UnitPrice { get; set; }

        [Display(Name = "Total Cost")]
        [DataType(DataType.Currency)]
        public decimal TotalCost { get; set; }

        [StringLength(100)]
        [Display(Name = "Carrier Name")]
        public string CarrierName { get; set; }

        [StringLength(50)]
        [Display(Name = "Vehicle Number")]
        public string VehicleNumber { get; set; }

        [StringLength(50)]
        [Display(Name = "Driver Name")]
        public string DriverName { get; set; }

        [StringLength(100)]
        [Display(Name = "Bill of Lading")]
        public string BillOfLading { get; set; }

        [Display(Name = "Temperature at Delivery")]
        public decimal? TemperatureAtDelivery { get; set; }

        [Display(Name = "Specific Gravity")]
        public decimal? SpecificGravity { get; set; }

        [Display(Name = "Quality Approved")]
        public bool QualityApproved { get; set; }

        [Display(Name = "Tank Level Before")]
        public decimal? TankLevelBefore { get; set; }

        [Display(Name = "Tank Level After")]
        public decimal? TankLevelAfter { get; set; }

        [Display(Name = "Received By")]
        public int ReceivedByUserId { get; set; }

        [StringLength(1000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("FuelContractId")]
        public virtual FuelContract FuelContract { get; set; }

        [ForeignKey("TankId")]
        public virtual FuelTank FuelTank { get; set; }

        [ForeignKey("ReceivedByUserId")]
        public virtual User ReceivedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public FuelDelivery()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
