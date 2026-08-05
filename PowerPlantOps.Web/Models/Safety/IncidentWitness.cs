using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("IncidentWitnesses")]
    public class IncidentWitness
    {
        [Key]
        public int WitnessId { get; set; }

        [Required]
        public int IncidentId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Witness Name")]
        public string WitnessName { get; set; }

        [StringLength(200)]
        [Display(Name = "Contact Information")]
        public string ContactInfo { get; set; }

        [StringLength(2000)]
        [Display(Name = "Statement")]
        public string Statement { get; set; }

        [Display(Name = "Statement Date")]
        [DataType(DataType.DateTime)]
        public DateTime? StatementDate { get; set; }

        [StringLength(100)]
        [Display(Name = "Department")]
        public string Department { get; set; }

        [StringLength(100)]
        [Display(Name = "Job Title")]
        public string JobTitle { get; set; }

        [Display(Name = "Is Employee")]
        public bool IsEmployee { get; set; }

        public int? EmployeeId { get; set; }

        [Display(Name = "Created Date")]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("IncidentId")]
        public virtual Incident Incident { get; set; }

        public IncidentWitness()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
