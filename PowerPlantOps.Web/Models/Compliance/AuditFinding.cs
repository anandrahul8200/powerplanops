using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Compliance
{
    [Table("AuditFindings")]
    public class AuditFinding
    {
        [Key]
        public int FindingId { get; set; }

        [Required]
        public int AuditId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Finding Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(4000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Severity")]
        public string Severity { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(100)]
        [Display(Name = "Area/Department")]
        public string Area { get; set; }

        [StringLength(2000)]
        [Display(Name = "Corrective Action")]
        public string CorrectiveAction { get; set; }

        [Display(Name = "Due Date")]
        [DataType(DataType.Date)]
        public DateTime? DueDate { get; set; }

        [Display(Name = "Closure Date")]
        [DataType(DataType.Date)]
        public DateTime? ClosureDate { get; set; }

        [Display(Name = "Assigned To")]
        public int? AssignedToUserId { get; set; }

        [Display(Name = "Verified By")]
        public int? VerifiedByUserId { get; set; }

        [StringLength(1000)]
        [Display(Name = "Evidence")]
        public string Evidence { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("AuditId")]
        public virtual ComplianceAudit Audit { get; set; }

        [ForeignKey("AssignedToUserId")]
        public virtual User AssignedTo { get; set; }

        [ForeignKey("VerifiedByUserId")]
        public virtual User VerifiedBy { get; set; }

        public AuditFinding()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
