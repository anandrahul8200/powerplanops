using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("IncidentInvestigations")]
    public class IncidentInvestigation
    {
        [Key]
        public int InvestigationId { get; set; }

        [Required]
        public int IncidentId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Investigation Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Lead Investigator")]
        public int LeadInvestigatorId { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.DateTime)]
        public DateTime StartDate { get; set; }

        [Display(Name = "Target Completion Date")]
        [DataType(DataType.DateTime)]
        public DateTime? TargetCompletionDate { get; set; }

        [Display(Name = "Actual Completion Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ActualCompletionDate { get; set; }

        [StringLength(4000)]
        [Display(Name = "Findings")]
        public string Findings { get; set; }

        [StringLength(4000)]
        [Display(Name = "Root Cause Analysis")]
        public string RootCauseAnalysis { get; set; }

        [StringLength(4000)]
        [Display(Name = "Recommendations")]
        public string Recommendations { get; set; }

        [StringLength(100)]
        [Display(Name = "Investigation Method")]
        public string InvestigationMethod { get; set; }

        [Display(Name = "Contributing Factors")]
        [StringLength(2000)]
        public string ContributingFactors { get; set; }

        [Display(Name = "Management Review Required")]
        public bool ManagementReviewRequired { get; set; }

        [Display(Name = "Management Reviewed")]
        public bool ManagementReviewed { get; set; }

        [Display(Name = "Management Review Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ManagementReviewDate { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("IncidentId")]
        public virtual Incident Incident { get; set; }

        [ForeignKey("LeadInvestigatorId")]
        public virtual User LeadInvestigator { get; set; }

        public virtual ICollection<InvestigationTeamMember> TeamMembers { get; set; }

        public IncidentInvestigation()
        {
            TeamMembers = new HashSet<InvestigationTeamMember>();
            CreatedDate = DateTime.Now;
        }
    }
}
