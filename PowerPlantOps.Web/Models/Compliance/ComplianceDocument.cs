using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Compliance
{
    [Table("ComplianceDocuments")]
    public class ComplianceDocument
    {
        [Key]
        public int DocumentId { get; set; }

        [Required]
        public int RequirementId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Document Title")]
        public string Title { get; set; }

        [StringLength(50)]
        [Display(Name = "Document Type")]
        public string DocumentType { get; set; }

        [StringLength(500)]
        [Display(Name = "File Path")]
        public string FilePath { get; set; }

        [StringLength(50)]
        [Display(Name = "Version")]
        public string Version { get; set; }

        [Display(Name = "Effective Date")]
        [DataType(DataType.Date)]
        public DateTime? EffectiveDate { get; set; }

        [Display(Name = "Expiry Date")]
        [DataType(DataType.Date)]
        public DateTime? ExpiryDate { get; set; }

        [Display(Name = "Uploaded By")]
        public int UploadedByUserId { get; set; }

        [Display(Name = "Upload Date")]
        [DataType(DataType.DateTime)]
        public DateTime UploadDate { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [ForeignKey("RequirementId")]
        public virtual RegulatoryRequirement Requirement { get; set; }

        [ForeignKey("UploadedByUserId")]
        public virtual User UploadedBy { get; set; }

        public ComplianceDocument()
        {
            UploadDate = DateTime.Now;
        }
    }
}
