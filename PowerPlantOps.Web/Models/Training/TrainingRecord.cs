using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Training
{
    [Table("TrainingRecords")]
    public class TrainingRecord
    {
        [Key]
        public int RecordId { get; set; }

        [Required]
        public int EmployeeId { get; set; }

        [Required]
        public int CourseId { get; set; }

        public int? SessionId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Display(Name = "Enrollment Date")]
        [DataType(DataType.Date)]
        public DateTime EnrollmentDate { get; set; }

        [Display(Name = "Completion Date")]
        [DataType(DataType.Date)]
        public DateTime? CompletionDate { get; set; }

        [Display(Name = "Score")]
        public decimal? Score { get; set; }

        [Display(Name = "Passed")]
        public bool? Passed { get; set; }

        [Display(Name = "Certificate Number")]
        [StringLength(50)]
        public string CertificateNumber { get; set; }

        [Display(Name = "Certificate Expiry")]
        [DataType(DataType.Date)]
        public DateTime? CertificateExpiry { get; set; }

        [Display(Name = "Hours Completed")]
        public decimal HoursCompleted { get; set; }

        [StringLength(1000)]
        [Display(Name = "Feedback")]
        public string Feedback { get; set; }

        [Display(Name = "Rating")]
        public int? Rating { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("EmployeeId")]
        public virtual Workforce.Employee Employee { get; set; }

        [ForeignKey("CourseId")]
        public virtual TrainingCourse Course { get; set; }

        [ForeignKey("SessionId")]
        public virtual TrainingSession Session { get; set; }

        public TrainingRecord()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
