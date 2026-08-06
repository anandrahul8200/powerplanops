using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Vendors
{
    [Table("Vendors")]
    public class Vendor
    {
        [Key]
        public int VendorId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Vendor Code")]
        public string VendorCode { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Company Name")]
        public string CompanyName { get; set; }

        [StringLength(100)]
        [Display(Name = "Contact Person")]
        public string ContactPerson { get; set; }

        [StringLength(200)]
        [Display(Name = "Email")]
        [DataType(DataType.EmailAddress)]
        public string Email { get; set; }

        [StringLength(20)]
        [Display(Name = "Phone")]
        public string Phone { get; set; }

        [StringLength(20)]
        [Display(Name = "Fax")]
        public string Fax { get; set; }

        [StringLength(500)]
        [Display(Name = "Address")]
        public string Address { get; set; }

        [StringLength(100)]
        [Display(Name = "City")]
        public string City { get; set; }

        [StringLength(50)]
        [Display(Name = "State")]
        public string State { get; set; }

        [StringLength(20)]
        [Display(Name = "Zip Code")]
        public string ZipCode { get; set; }

        [StringLength(50)]
        [Display(Name = "Country")]
        public string Country { get; set; }

        [StringLength(200)]
        [Display(Name = "Website")]
        public string Website { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [StringLength(50)]
        [Display(Name = "Tax ID")]
        public string TaxId { get; set; }

        [StringLength(50)]
        [Display(Name = "Payment Terms")]
        public string PaymentTerms { get; set; }

        [Display(Name = "Credit Limit")]
        [DataType(DataType.Currency)]
        public decimal? CreditLimit { get; set; }

        [Display(Name = "Current Balance")]
        [DataType(DataType.Currency)]
        public decimal CurrentBalance { get; set; }

        [Display(Name = "Rating")]
        public int? Rating { get; set; }

        [Display(Name = "Is Preferred")]
        public bool IsPreferred { get; set; }

        [Display(Name = "Is Approved")]
        public bool IsApproved { get; set; }

        [Display(Name = "Approval Date")]
        [DataType(DataType.Date)]
        public DateTime? ApprovalDate { get; set; }

        [StringLength(500)]
        [Display(Name = "Banking Details")]
        public string BankingDetails { get; set; }

        [StringLength(200)]
        [Display(Name = "Insurance Certificate")]
        public string InsuranceCertificate { get; set; }

        [Display(Name = "Insurance Expiry")]
        [DataType(DataType.Date)]
        public DateTime? InsuranceExpiry { get; set; }

        [StringLength(2000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        public virtual ICollection<VendorContact> Contacts { get; set; }
        public virtual ICollection<VendorPerformance> PerformanceRecords { get; set; }

        public Vendor()
        {
            Contacts = new HashSet<VendorContact>();
            PerformanceRecords = new HashSet<VendorPerformance>();
            CreatedDate = DateTime.Now;
        }
    }
}
