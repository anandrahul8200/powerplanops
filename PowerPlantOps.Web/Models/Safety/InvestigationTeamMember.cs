using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("InvestigationTeamMembers")]
    public class InvestigationTeamMember
    {
        [Key]
        public int MemberId { get; set; }

        [Required]
        public int InvestigationId { get; set; }

        [Required]
        public int UserId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Role")]
        public string Role { get; set; }

        [Display(Name = "Assigned Date")]
        [DataType(DataType.DateTime)]
        public DateTime AssignedDate { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [ForeignKey("InvestigationId")]
        public virtual IncidentInvestigation Investigation { get; set; }

        [ForeignKey("UserId")]
        public virtual User User { get; set; }

        public InvestigationTeamMember()
        {
            AssignedDate = DateTime.Now;
        }
    }
}
