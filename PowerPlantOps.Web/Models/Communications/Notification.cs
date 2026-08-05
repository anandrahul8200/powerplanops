using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Communications
{
    [Table("Notifications")]
    public class Notification
    {
        [Key]
        public int NotificationId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(2000)]
        [Display(Name = "Message")]
        public string Message { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Type")]
        public string NotificationType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Priority")]
        public string Priority { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Recipient")]
        public int RecipientUserId { get; set; }

        [Display(Name = "Sender")]
        public int? SenderUserId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Read Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ReadDate { get; set; }

        [Display(Name = "Expires Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ExpiresDate { get; set; }

        [StringLength(200)]
        [Display(Name = "Action URL")]
        public string ActionUrl { get; set; }

        [StringLength(100)]
        [Display(Name = "Reference Type")]
        public string ReferenceType { get; set; }

        [Display(Name = "Reference Id")]
        public int? ReferenceId { get; set; }

        [Display(Name = "Is Read")]
        public bool IsRead { get; set; }

        [Display(Name = "Is Dismissed")]
        public bool IsDismissed { get; set; }

        [ForeignKey("RecipientUserId")]
        public virtual User Recipient { get; set; }

        [ForeignKey("SenderUserId")]
        public virtual User Sender { get; set; }

        public Notification()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
