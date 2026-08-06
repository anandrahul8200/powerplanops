using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("Incidents")]
    public class Incident
    {
        [Key]
        public int IncidentId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Incident Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(4000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [Display(Name = "Incident Date")]
        [DataType(DataType.DateTime)]
        public DateTime IncidentDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Severity")]
        public string Severity { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [StringLength(500)]
        [Display(Name = "Root Cause")]
        public string RootCause { get; set; }

        [StringLength(2000)]
        [Display(Name = "Corrective Actions")]
        public string CorrectiveActions { get; set; }

        [StringLength(2000)]
        [Display(Name = "Preventive Measures")]
        public string PreventiveMeasures { get; set; }

        [Display(Name = "Reported By")]
        public int ReportedByUserId { get; set; }

        [Display(Name = "Assigned To")]
        public int? AssignedToUserId { get; set; }

        [Display(Name = "Plant")]
        public int PlantId { get; set; }

        [Display(Name = "Equipment")]
        public int? EquipmentId { get; set; }

        [Display(Name = "Investigation Required")]
        public bool InvestigationRequired { get; set; }

        [Display(Name = "OSHA Reportable")]
        public bool OshaReportable { get; set; }

        [Display(Name = "Lost Time Incident")]
        public bool LostTimeIncident { get; set; }

        [Display(Name = "Days Lost")]
        public int? DaysLost { get; set; }

        [Display(Name = "Near Miss")]
        public bool IsNearMiss { get; set; }

        [StringLength(100)]
        [Display(Name = "Incident Category")]
        public string Category { get; set; }

        [StringLength(100)]
        [Display(Name = "Weather Conditions")]
        public string WeatherConditions { get; set; }

        [Display(Name = "Witnesses Count")]
        public int WitnessesCount { get; set; }

        [Display(Name = "Date Closed")]
        [DataType(DataType.DateTime)]
        public DateTime? DateClosed { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("EquipmentId")]
        public virtual Equipment Equipment { get; set; }

        [ForeignKey("ReportedByUserId")]
        public virtual User ReportedBy { get; set; }

        [ForeignKey("AssignedToUserId")]
        public virtual User AssignedTo { get; set; }

        public virtual ICollection<IncidentWitness> Witnesses { get; set; }
        public virtual ICollection<IncidentAttachment> Attachments { get; set; }
        public virtual ICollection<IncidentInvestigation> Investigations { get; set; }
        public virtual ICollection<SafetyAction> SafetyActions { get; set; }

        public Incident()
        {
            Witnesses = new HashSet<IncidentWitness>();
            Attachments = new HashSet<IncidentAttachment>();
            Investigations = new HashSet<IncidentInvestigation>();
            SafetyActions = new HashSet<SafetyAction>();
            CreatedDate = DateTime.Now;
        }
    }
}
