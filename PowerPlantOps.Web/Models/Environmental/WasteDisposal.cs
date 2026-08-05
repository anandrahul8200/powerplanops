using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Environmental
{
    [Table("WasteDisposals")]
    public class WasteDisposal
    {
        [Key]
        public int DisposalId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Disposal Number")]
        public string DisposalNumber { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Waste Type")]
        public string WasteType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Waste Classification")]
        public string WasteClassification { get; set; }

        [Required]
        [Display(Name = "Quantity")]
        public decimal Quantity { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Disposal Method")]
        public string DisposalMethod { get; set; }

        [StringLength(200)]
        [Display(Name = "Disposal Facility")]
        public string DisposalFacility { get; set; }

        [StringLength(100)]
        [Display(Name = "Transporter")]
        public string Transporter { get; set; }

        [StringLength(50)]
        [Display(Name = "Manifest Number")]
        public string ManifestNumber { get; set; }

        [Display(Name = "Collection Date")]
        [DataType(DataType.Date)]
        public DateTime? CollectionDate { get; set; }

        [Display(Name = "Disposal Date")]
        [DataType(DataType.Date)]
        public DateTime? DisposalDate { get; set; }

        [Display(Name = "Cost")]
        [DataType(DataType.Currency)]
        public decimal? Cost { get; set; }

        [Display(Name = "Hazardous")]
        public bool IsHazardous { get; set; }

        [StringLength(2000)]
        [Display(Name = "Special Handling Instructions")]
        public string SpecialHandling { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public WasteDisposal()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
