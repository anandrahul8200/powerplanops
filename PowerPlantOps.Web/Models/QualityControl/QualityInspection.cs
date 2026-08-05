using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.QualityControl
{
    [Table("QualityInspections")]
    public class QualityInspection
    {
        [Key]
        public int InspectionId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Inspection Number")]
        public string InspectionNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Inspection Type")]
        public string InspectionType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        public int PlantId { get; set; }

        public int? EquipmentId { get; set; }

        [Display(Name = "Inspection Date")]
        [DataType(DataType.DateTime)]
        public DateTime InspectionDate { get; set; }

        [Display(Name = "Inspector")]
        public int InspectorId { get; set; }

        [Display(Name = "Overall Result")]
        [StringLength(50)]
        public string OverallResult { get; set; }

        [Display(Name = "Score (%)")]
        public decimal? ScorePercent { get; set; }

        [StringLength(4000)]
        [Display(Name = "Findings")]
        public string Findings { get; set; }

        [StringLength(2000)]
        [Display(Name = "Recommendations")]
        public string Recommendations { get; set; }

        [Display(Name = "Follow-Up Required")]
        public bool FollowUpRequired { get; set; }

        [Display(Name = "Follow-Up Date")]
        [DataType(DataType.Date)]
        public DateTime? FollowUpDate { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("EquipmentId")]
        public virtual Equipment Equipment { get; set; }

        [ForeignKey("InspectorId")]
        public virtual User Inspector { get; set; }

        public virtual ICollection<QualityTestResult> TestResults { get; set; }

        public QualityInspection()
        {
            TestResults = new HashSet<QualityTestResult>();
            CreatedDate = DateTime.Now;
        }
    }
}
