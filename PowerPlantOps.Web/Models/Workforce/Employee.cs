using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Workforce
{
    [Table("Employees")]
    public class Employee
    {
        [Key]
        public int EmployeeId { get; set; }

        [Required]
        [StringLength(20)]
        [Display(Name = "Employee Number")]
        public string EmployeeNumber { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        [StringLength(100)]
        [Display(Name = "Middle Name")]
        public string MiddleName { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Email")]
        [DataType(DataType.EmailAddress)]
        public string Email { get; set; }

        [StringLength(20)]
        [Display(Name = "Phone")]
        [DataType(DataType.PhoneNumber)]
        public string Phone { get; set; }

        [StringLength(20)]
        [Display(Name = "Mobile")]
        [DataType(DataType.PhoneNumber)]
        public string Mobile { get; set; }

        [Display(Name = "Date of Birth")]
        [DataType(DataType.Date)]
        public DateTime? DateOfBirth { get; set; }

        [Display(Name = "Hire Date")]
        [DataType(DataType.Date)]
        public DateTime HireDate { get; set; }

        [Display(Name = "Termination Date")]
        [DataType(DataType.Date)]
        public DateTime? TerminationDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Job Title")]
        public string JobTitle { get; set; }

        [Required]
        public int DepartmentId { get; set; }

        public int PlantId { get; set; }

        public int? SupervisorId { get; set; }

        [StringLength(50)]
        [Display(Name = "Employment Type")]
        public string EmploymentType { get; set; }

        [StringLength(50)]
        [Display(Name = "Shift Pattern")]
        public string ShiftPattern { get; set; }

        [Display(Name = "Hourly Rate")]
        [DataType(DataType.Currency)]
        public decimal? HourlyRate { get; set; }

        [Display(Name = "Annual Salary")]
        [DataType(DataType.Currency)]
        public decimal? AnnualSalary { get; set; }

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

        [StringLength(100)]
        [Display(Name = "Emergency Contact Name")]
        public string EmergencyContactName { get; set; }

        [StringLength(20)]
        [Display(Name = "Emergency Contact Phone")]
        public string EmergencyContactPhone { get; set; }

        [StringLength(100)]
        [Display(Name = "Emergency Contact Relationship")]
        public string EmergencyContactRelationship { get; set; }

        [Display(Name = "Active Safety Certifications")]
        public int ActiveCertificationsCount { get; set; }

        [Display(Name = "Years of Service")]
        public decimal YearsOfService { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        [NotMapped]
        public string FullName => $"{FirstName} {LastName}";

        [ForeignKey("DepartmentId")]
        public virtual Department Department { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("SupervisorId")]
        public virtual Employee Supervisor { get; set; }

        public virtual ICollection<Employee> DirectReports { get; set; }
        public virtual ICollection<EmployeeCertification> Certifications { get; set; }
        public virtual ICollection<EmployeeShift> Shifts { get; set; }
        public virtual ICollection<TimeEntry> TimeEntries { get; set; }
        public virtual ICollection<LeaveRequest> LeaveRequests { get; set; }

        public Employee()
        {
            DirectReports = new HashSet<Employee>();
            Certifications = new HashSet<EmployeeCertification>();
            Shifts = new HashSet<EmployeeShift>();
            TimeEntries = new HashSet<TimeEntry>();
            LeaveRequests = new HashSet<LeaveRequest>();
            CreatedDate = DateTime.Now;
        }
    }
}
