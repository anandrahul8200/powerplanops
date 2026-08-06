using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("SafetyActions")]
    public class SafetyAction
    {
        [Key]
        public int ActionId { get; set; }

        public int? IncidentId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Action Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Priority")]
        public string Priority { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Action Type")]
        public string ActionType { get; set; }

        [Display(Name = "Assigned To")]
        public int AssignedToUserId { get; set; }

        [Display(Name = "Due Date")]
        [DataType(DataType.DateTime)]
        public DateTime DueDate { get; set; }

        [Display(Name = "Completion Date")]
        [DataType(DataType.DateTime)]
        public DateTime? CompletionDate { get; set; }

        [StringLength(2000)]
        [Display(Name = "Completion Notes")]
        public string CompletionNotes { get; set; }

        [Display(Name = "Verified By")]
        public int? VerifiedByUserId { get; set; }

        [Display(Name = "Verification Date")]
        [DataType(DataType.DateTime)]
        public DateTime? VerificationDate { get; set; }

        [Display(Name = "Cost Estimate")]
        [DataType(DataType.Currency)]
        public decimal? CostEstimate { get; set; }

        [Display(Name = "Actual Cost")]
        [DataType(DataType.Currency)]
        public decimal? ActualCost { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("IncidentId")]
        public virtual Incident Incident { get; set; }

        [ForeignKey("AssignedToUserId")]
        public virtual User AssignedTo { get; set; }

        [ForeignKey("VerifiedByUserId")]
        public virtual User VerifiedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public SafetyAction()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
