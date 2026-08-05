using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Workforce
{
    [Table("Departments")]
    public class Department
    {
        [Key]
        public int DepartmentId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Department Name")]
        public string Name { get; set; }

        [StringLength(20)]
        [Display(Name = "Department Code")]
        public string Code { get; set; }

        [StringLength(500)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        public int? ManagerId { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Budget")]
        [DataType(DataType.Currency)]
        public decimal? AnnualBudget { get; set; }

        [StringLength(50)]
        [Display(Name = "Cost Center")]
        public string CostCenter { get; set; }

        [Display(Name = "Headcount")]
        public int Headcount { get; set; }

        [Display(Name = "Active")]
        public bool IsActive { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("ManagerId")]
        public virtual Employee Manager { get; set; }

        public virtual ICollection<Employee> Employees { get; set; }

        public Department()
        {
            Employees = new HashSet<Employee>();
            IsActive = true;
            CreatedDate = DateTime.Now;
        }
    }
}
