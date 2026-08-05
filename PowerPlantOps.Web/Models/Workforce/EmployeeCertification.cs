using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Workforce
{
    [Table("EmployeeCertifications")]
    public class EmployeeCertification
    {
        [Key]
        public int CertificationId { get; set; }

        [Required]
        public int EmployeeId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Certification Name")]
        public string CertificationName { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Issuing Authority")]
        public string IssuingAuthority { get; set; }

        [StringLength(50)]
        [Display(Name = "Certificate Number")]
        public string CertificateNumber { get; set; }

        [Required]
        [Display(Name = "Issue Date")]
        [DataType(DataType.Date)]
        public DateTime IssueDate { get; set; }

        [Display(Name = "Expiry Date")]
        [DataType(DataType.Date)]
        public DateTime? ExpiryDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [Display(Name = "Renewal Required")]
        public bool RenewalRequired { get; set; }

        [Display(Name = "Renewal Reminder Days")]
        public int? RenewalReminderDays { get; set; }

        [StringLength(500)]
        [Display(Name = "Document Path")]
        public string DocumentPath { get; set; }

        [StringLength(1000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("EmployeeId")]
        public virtual Employee Employee { get; set; }

        public EmployeeCertification()
        {
            CreatedDate = DateTime.Now;
        }
    }
}
