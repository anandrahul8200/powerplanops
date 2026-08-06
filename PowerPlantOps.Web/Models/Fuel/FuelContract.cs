using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Fuel
{
    [Table("FuelContracts")]
    public class FuelContract
    {
        [Key]
        public int ContractId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Contract Number")]
        public string ContractNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Contract Title")]
        public string Title { get; set; }

        [Required]
        public int VendorId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Fuel Type")]
        public string FuelType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.Date)]
        public DateTime StartDate { get; set; }

        [Display(Name = "End Date")]
        [DataType(DataType.Date)]
        public DateTime EndDate { get; set; }

        [Display(Name = "Contracted Volume")]
        public decimal ContractedVolume { get; set; }

        [Display(Name = "Delivered Volume")]
        public decimal DeliveredVolume { get; set; }

        [Display(Name = "Price Per Unit")]
        [DataType(DataType.Currency)]
        public decimal PricePerUnit { get; set; }

        [StringLength(50)]
        [Display(Name = "Pricing Model")]
        public string PricingModel { get; set; }

        [Display(Name = "Minimum Take Or Pay")]
        public decimal? MinimumTakeOrPay { get; set; }

        [Display(Name = "Contract Value")]
        [DataType(DataType.Currency)]
        public decimal ContractValue { get; set; }

        [StringLength(50)]
        [Display(Name = "Delivery Frequency")]
        public string DeliveryFrequency { get; set; }

        [StringLength(100)]
        [Display(Name = "Delivery Point")]
        public string DeliveryPoint { get; set; }

        [StringLength(2000)]
        [Display(Name = "Terms and Conditions")]
        public string TermsAndConditions { get; set; }

        [Display(Name = "Auto Renewal")]
        public bool AutoRenewal { get; set; }

        [Display(Name = "Notice Period (Days)")]
        public int? NoticePeriodDays { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("VendorId")]
        public virtual Vendors.Vendor Vendor { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<FuelDelivery> Deliveries { get; set; }

        public FuelContract()
        {
            Deliveries = new HashSet<FuelDelivery>();
            CreatedDate = DateTime.Now;
        }
    }
}
