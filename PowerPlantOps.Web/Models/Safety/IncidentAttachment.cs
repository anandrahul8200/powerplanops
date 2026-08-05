using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Safety
{
    [Table("IncidentAttachments")]
    public class IncidentAttachment
    {
        [Key]
        public int AttachmentId { get; set; }

        [Required]
        public int IncidentId { get; set; }

        [Required]
        [StringLength(255)]
        [Display(Name = "File Name")]
        public string FileName { get; set; }

        [Required]
        [StringLength(500)]
        [Display(Name = "File Path")]
        public string FilePath { get; set; }

        [StringLength(100)]
        [Display(Name = "Content Type")]
        public string ContentType { get; set; }

        [Display(Name = "File Size (bytes)")]
        public long FileSize { get; set; }

        [StringLength(500)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [StringLength(50)]
        [Display(Name = "Attachment Type")]
        public string AttachmentType { get; set; }

        [Display(Name = "Uploaded By")]
        public int UploadedByUserId { get; set; }

        [Display(Name = "Upload Date")]
        [DataType(DataType.DateTime)]
        public DateTime UploadDate { get; set; }

        [ForeignKey("IncidentId")]
        public virtual Incident Incident { get; set; }

        [ForeignKey("UploadedByUserId")]
        public virtual User UploadedBy { get; set; }

        public IncidentAttachment()
        {
            UploadDate = DateTime.Now;
        }
    }
}
