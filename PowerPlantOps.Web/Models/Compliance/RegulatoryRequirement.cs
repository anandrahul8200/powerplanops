using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Compliance
{
    [Table("RegulatoryRequirements")]
    public class RegulatoryRequirement
    {
        [Key]
        public int RequirementId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Requirement Code")]
        public string RequirementCode { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(4000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Regulatory Body")]
        public string RegulatoryBody { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [StringLength(50)]
        [Display(Name = "Jurisdiction")]
        public string Jurisdiction { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Effective Date")]
        [DataType(DataType.Date)]
        public DateTime EffectiveDate { get; set; }

        [Display(Name = "Review Date")]
        [DataType(DataType.Date)]
        public DateTime? ReviewDate { get; set; }

        [Display(Name = "Compliance Due Date")]
        [DataType(DataType.Date)]
        public DateTime? ComplianceDueDate { get; set; }

        [StringLength(50)]
        [Display(Name = "Frequency")]
        public string Frequency { get; set; }

        [StringLength(50)]
        [Display(Name = "Risk Level")]
        public string RiskLevel { get; set; }

        [Display(Name = "Penalty Amount")]
        [DataType(DataType.Currency)]
        public decimal? PenaltyAmount { get; set; }

        [StringLength(2000)]
        [Display(Name = "Compliance Actions")]
        public string ComplianceActions { get; set; }

        [Display(Name = "Responsible Person")]
        public int? ResponsibleUserId { get; set; }

        [Display(Name = "Applicable to All Plants")]
        public bool ApplicableToAllPlants { get; set; }

        public int? PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("ResponsibleUserId")]
        public virtual User ResponsibleUser { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<ComplianceAudit> Audits { get; set; }
        public virtual ICollection<ComplianceDocument> Documents { get; set; }

        public RegulatoryRequirement()
        {
            Audits = new HashSet<ComplianceAudit>();
            Documents = new HashSet<ComplianceDocument>();
            CreatedDate = DateTime.Now;
        }
    }
}
