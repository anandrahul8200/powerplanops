using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models
{
    [Table("MaintenanceOrders")]
    public class MaintenanceOrder
    {
        [Key]
        public int OrderId { get; set; }

        [Required]
        public int EquipmentId { get; set; }

        [Required]
        [StringLength(200)]
        public string Description { get; set; }

        [StringLength(20)]
        public string Priority { get; set; } // Low, Medium, High, Critical

        [StringLength(20)]
        public string Status { get; set; } // Open, InProgress, Completed, Cancelled

        [StringLength(50)]
        [Display(Name = "Work Order #")]
        public string WorkOrderNumber { get; set; }

        [StringLength(100)]
        [Display(Name = "Assigned To")]
        public string AssignedTo { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.Date)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Due Date")]
        [DataType(DataType.Date)]
        public DateTime? DueDate { get; set; }

        [Display(Name = "Completed Date")]
        [DataType(DataType.Date)]
        public DateTime? CompletedDate { get; set; }

        [Display(Name = "Estimated Cost")]
        [DataType(DataType.Currency)]
        public decimal? EstimatedCost { get; set; }

        [Display(Name = "Actual Cost")]
        [DataType(DataType.Currency)]
        public decimal? ActualCost { get; set; }

        [StringLength(1000)]
        [Display(Name = "Technician Notes")]
        public string TechnicianNotes { get; set; }

        // Navigation property
        [ForeignKey("EquipmentId")]
        public virtual Equipment Equipment { get; set; }
    }
}
