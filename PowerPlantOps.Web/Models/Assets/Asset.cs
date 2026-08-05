using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Assets
{
    [Table("Assets")]
    public class Asset
    {
        [Key]
        public int AssetId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Asset Number")]
        public string AssetNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Asset Name")]
        public string Name { get; set; }

        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        public int CategoryId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Condition")]
        public string Condition { get; set; }

        [Display(Name = "Purchase Date")]
        [DataType(DataType.Date)]
        public DateTime? PurchaseDate { get; set; }

        [Display(Name = "Installation Date")]
        [DataType(DataType.Date)]
        public DateTime? InstallationDate { get; set; }

        [Display(Name = "Commissioning Date")]
        [DataType(DataType.Date)]
        public DateTime? CommissioningDate { get; set; }

        [Display(Name = "Decommissioning Date")]
        [DataType(DataType.Date)]
        public DateTime? DecommissioningDate { get; set; }

        [Display(Name = "Original Cost")]
        [DataType(DataType.Currency)]
        public decimal? OriginalCost { get; set; }

        [Display(Name = "Current Book Value")]
        [DataType(DataType.Currency)]
        public decimal? CurrentBookValue { get; set; }

        [Display(Name = "Salvage Value")]
        [DataType(DataType.Currency)]
        public decimal? SalvageValue { get; set; }

        [Display(Name = "Replacement Cost")]
        [DataType(DataType.Currency)]
        public decimal? ReplacementCost { get; set; }

        [StringLength(50)]
        [Display(Name = "Depreciation Method")]
        public string DepreciationMethod { get; set; }

        [Display(Name = "Useful Life (Years)")]
        public int? UsefulLifeYears { get; set; }

        [StringLength(100)]
        [Display(Name = "Manufacturer")]
        public string Manufacturer { get; set; }

        [StringLength(100)]
        [Display(Name = "Model")]
        public string Model { get; set; }

        [StringLength(100)]
        [Display(Name = "Serial Number")]
        public string SerialNumber { get; set; }

        [StringLength(100)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [StringLength(50)]
        [Display(Name = "Barcode")]
        public string Barcode { get; set; }

        [Display(Name = "Warranty Expiry")]
        [DataType(DataType.Date)]
        public DateTime? WarrantyExpiry { get; set; }

        [Display(Name = "Last Maintenance Date")]
        [DataType(DataType.Date)]
        public DateTime? LastMaintenanceDate { get; set; }

        [Display(Name = "Next Maintenance Date")]
        [DataType(DataType.Date)]
        public DateTime? NextMaintenanceDate { get; set; }

        [Display(Name = "Running Hours")]
        public decimal? RunningHours { get; set; }

        [Display(Name = "Criticality")]
        [StringLength(50)]
        public string Criticality { get; set; }

        [Display(Name = "Insurance Policy")]
        [StringLength(100)]
        public string InsurancePolicy { get; set; }

        public int PlantId { get; set; }
        public int? EquipmentId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        [ForeignKey("CategoryId")]
        public virtual AssetCategory Category { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("EquipmentId")]
        public virtual Equipment Equipment { get; set; }

        public virtual ICollection<AssetMaintenanceHistory> MaintenanceHistory { get; set; }

        public Asset()
        {
            MaintenanceHistory = new HashSet<AssetMaintenanceHistory>();
            CreatedDate = DateTime.Now;
        }
    }
}
