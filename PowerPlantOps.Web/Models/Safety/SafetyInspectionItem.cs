using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("SafetyInspectionItems")]
    public class SafetyInspectionItem
    {
        [Key]
        public int ItemId { get; set; }

        [Required]
        public int InspectionId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Check Item")]
        public string CheckItem { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Result")]
        public string Result { get; set; }

        [StringLength(1000)]
        [Display(Name = "Comments")]
        public string Comments { get; set; }

        [StringLength(50)]
        [Display(Name = "Risk Level")]
        public string RiskLevel { get; set; }

        [Display(Name = "Photo Required")]
        public bool PhotoRequired { get; set; }

        [Display(Name = "Photo Taken")]
        public bool PhotoTaken { get; set; }

        [StringLength(500)]
        [Display(Name = "Photo Path")]
        public string PhotoPath { get; set; }

        [Display(Name = "Corrective Action Required")]
        public bool CorrectiveActionRequired { get; set; }

        [Display(Name = "Sort Order")]
        public int SortOrder { get; set; }

        [ForeignKey("InspectionId")]
        public virtual SafetyInspection Inspection { get; set; }
    }
}
