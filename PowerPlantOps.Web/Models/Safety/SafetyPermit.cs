using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("SafetyPermits")]
    public class SafetyPermit
    {
        [Key]
        public int PermitId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Permit Number")]
        public string PermitNumber { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Permit Type")]
        public string PermitType { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Work Description")]
        public string WorkDescription { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [Display(Name = "Requested By")]
        public int RequestedByUserId { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        [Display(Name = "Issue Date")]
        [DataType(DataType.DateTime)]
        public DateTime? IssueDate { get; set; }

        [Display(Name = "Expiry Date")]
        [DataType(DataType.DateTime)]
        public DateTime ExpiryDate { get; set; }

        [Display(Name = "Closed Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ClosedDate { get; set; }

        [StringLength(2000)]
        [Display(Name = "Safety Precautions")]
        public string SafetyPrecautions { get; set; }

        [StringLength(1000)]
        [Display(Name = "Required PPE")]
        public string RequiredPPE { get; set; }

        [StringLength(1000)]
        [Display(Name = "Hazards Identified")]
        public string HazardsIdentified { get; set; }

        [Display(Name = "Gas Testing Required")]
        public bool GasTestingRequired { get; set; }

        [Display(Name = "Confined Space")]
        public bool IsConfinedSpace { get; set; }

        [Display(Name = "Hot Work")]
        public bool IsHotWork { get; set; }

        [Display(Name = "Working at Heights")]
        public bool IsWorkingAtHeights { get; set; }

        [Display(Name = "Electrical Isolation Required")]
        public bool ElectricalIsolationRequired { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("RequestedByUserId")]
        public virtual User RequestedBy { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        public virtual ICollection<PermitIsolation> Isolations { get; set; }

        public SafetyPermit()
        {
            Isolations = new HashSet<PermitIsolation>();
            CreatedDate = DateTime.Now;
        }
    }
}
