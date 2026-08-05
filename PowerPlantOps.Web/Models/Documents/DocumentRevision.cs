using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Documents
{
    [Table("DocumentRevisions")]
    public class DocumentRevision
    {
        [Key]
        public int RevisionId { get; set; }

        [Required]
        public int DocumentId { get; set; }

        [Required]
        [StringLength(20)]
        [Display(Name = "Revision Number")]
        public string RevisionNumber { get; set; }

        [StringLength(2000)]
        [Display(Name = "Change Description")]
        public string ChangeDescription { get; set; }

        [StringLength(500)]
        [Display(Name = "File Path")]
        public string FilePath { get; set; }

        [Display(Name = "Revised By")]
        public int RevisedByUserId { get; set; }

        [Display(Name = "Revision Date")]
        [DataType(DataType.DateTime)]
        public DateTime RevisionDate { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        [Display(Name = "Approval Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ApprovalDate { get; set; }

        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [ForeignKey("DocumentId")]
        public virtual Document Document { get; set; }

        [ForeignKey("RevisedByUserId")]
        public virtual User RevisedBy { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        public DocumentRevision()
        {
            RevisionDate = DateTime.Now;
        }
    }
}
