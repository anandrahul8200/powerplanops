using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("SafetyInspections")]
    public class SafetyInspection
    {
        [Key]
        public int InspectionId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Inspection Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Inspection Type")]
        public string InspectionType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Display(Name = "Area/Zone")]
        [StringLength(100)]
        public string AreaZone { get; set; }

        [Display(Name = "Inspector")]
        public int InspectorId { get; set; }

        [Display(Name = "Scheduled Date")]
        [DataType(DataType.DateTime)]
        public DateTime ScheduledDate { get; set; }

        [Display(Name = "Completed Date")]
        [DataType(DataType.DateTime)]
        public DateTime? CompletedDate { get; set; }

        [Display(Name = "Next Inspection Date")]
        [DataType(DataType.DateTime)]
        public DateTime? NextInspectionDate { get; set; }

        [StringLength(4000)]
        [Display(Name = "Findings Summary")]
        public string FindingsSummary { get; set; }

        [Display(Name = "Overall Score")]
        public decimal? OverallScore { get; set; }

        [Display(Name = "Pass/Fail")]
        public bool? Passed { get; set; }

        [Display(Name = "Critical Findings Count")]
        public int CriticalFindingsCount { get; set; }

        [Display(Name = "Non-Critical Findings Count")]
        public int NonCriticalFindingsCount { get; set; }

        [StringLength(2000)]
        [Display(Name = "Corrective Actions Required")]
        public string CorrectiveActionsRequired { get; set; }

        [Display(Name = "Follow-Up Required")]
        public bool FollowUpRequired { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("InspectorId")]
        public virtual User Inspector { get; set; }

        public virtual ICollection<SafetyInspectionItem> InspectionItems { get; set; }

        public SafetyInspection()
        {
            InspectionItems = new HashSet<SafetyInspectionItem>();
            CreatedDate = DateTime.Now;
        }
    }
}
