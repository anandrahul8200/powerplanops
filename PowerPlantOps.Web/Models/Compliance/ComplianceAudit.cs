using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Compliance
{
    [Table("ComplianceAudits")]
    public class ComplianceAudit
    {
        [Key]
        public int AuditId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Audit Number")]
        public string AuditNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Audit Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Audit Type")]
        public string AuditType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        public int? RequirementId { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Planned Date")]
        [DataType(DataType.Date)]
        public DateTime PlannedDate { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.Date)]
        public DateTime? StartDate { get; set; }

        [Display(Name = "End Date")]
        [DataType(DataType.Date)]
        public DateTime? EndDate { get; set; }

        [Display(Name = "Lead Auditor")]
        public int LeadAuditorId { get; set; }

        [StringLength(100)]
        [Display(Name = "Audit Firm")]
        public string AuditFirm { get; set; }

        [StringLength(50)]
        [Display(Name = "Scope")]
        public string Scope { get; set; }

        [Display(Name = "Overall Rating")]
        [StringLength(50)]
        public string OverallRating { get; set; }

        [Display(Name = "Findings Count")]
        public int FindingsCount { get; set; }

        [Display(Name = "Critical Findings")]
        public int CriticalFindings { get; set; }

        [Display(Name = "Major Findings")]
        public int MajorFindings { get; set; }

        [Display(Name = "Minor Findings")]
        public int MinorFindings { get; set; }

        [StringLength(4000)]
        [Display(Name = "Summary")]
        public string Summary { get; set; }

        [StringLength(4000)]
        [Display(Name = "Recommendations")]
        public string Recommendations { get; set; }

        [Display(Name = "Follow-Up Date")]
        [DataType(DataType.Date)]
        public DateTime? FollowUpDate { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("RequirementId")]
        public virtual RegulatoryRequirement Requirement { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("LeadAuditorId")]
        public virtual User LeadAuditor { get; set; }

        public virtual ICollection<AuditFinding> AuditFindings { get; set; }

        public ComplianceAudit()
        {
            AuditFindings = new HashSet<AuditFinding>();
            CreatedDate = DateTime.Now;
        }
    }
}
