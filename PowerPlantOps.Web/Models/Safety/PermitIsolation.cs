using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("PermitIsolations")]
    public class PermitIsolation
    {
        [Key]
        public int IsolationId { get; set; }

        [Required]
        public int PermitId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Isolation Point")]
        public string IsolationPoint { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Isolation Type")]
        public string IsolationType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(50)]
        [Display(Name = "Lock Number")]
        public string LockNumber { get; set; }

        [StringLength(50)]
        [Display(Name = "Tag Number")]
        public string TagNumber { get; set; }

        [Display(Name = "Isolated By")]
        public int? IsolatedByUserId { get; set; }

        [Display(Name = "Isolation Date")]
        [DataType(DataType.DateTime)]
        public DateTime? IsolationDate { get; set; }

        [Display(Name = "De-Isolated By")]
        public int? DeIsolatedByUserId { get; set; }

        [Display(Name = "De-Isolation Date")]
        [DataType(DataType.DateTime)]
        public DateTime? DeIsolationDate { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [ForeignKey("PermitId")]
        public virtual SafetyPermit Permit { get; set; }

        [ForeignKey("IsolatedByUserId")]
        public virtual User IsolatedBy { get; set; }

        [ForeignKey("DeIsolatedByUserId")]
        public virtual User DeIsolatedBy { get; set; }
    }
}
