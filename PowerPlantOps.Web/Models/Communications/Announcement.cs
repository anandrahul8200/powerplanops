using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Communications
{
    [Table("Announcements")]
    public class Announcement
    {
        [Key]
        public int AnnouncementId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(4000)]
        [Display(Name = "Content")]
        public string Content { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Priority")]
        public string Priority { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Published By")]
        public int PublishedByUserId { get; set; }

        [Display(Name = "Publish Date")]
        [DataType(DataType.DateTime)]
        public DateTime PublishDate { get; set; }

        [Display(Name = "Expiry Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ExpiryDate { get; set; }

        [Display(Name = "Target Audience")]
        [StringLength(200)]
        public string TargetAudience { get; set; }

        public int? PlantId { get; set; }

        [Display(Name = "Is Pinned")]
        public bool IsPinned { get; set; }

        [Display(Name = "Requires Acknowledgment")]
        public bool RequiresAcknowledgment { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PublishedByUserId")]
        public virtual User PublishedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public Announcement()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
