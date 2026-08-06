using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Scheduling
{
    [Table("ScheduleTasks")]
    public class ScheduleTask
    {
        [Key]
        public int TaskId { get; set; }

        [Required]
        public int ScheduleId { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Task Name")]
        public string TaskName { get; set; }

        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Priority")]
        public string Priority { get; set; }

        [Display(Name = "Planned Start")]
        [DataType(DataType.DateTime)]
        public DateTime PlannedStart { get; set; }

        [Display(Name = "Planned End")]
        [DataType(DataType.DateTime)]
        public DateTime PlannedEnd { get; set; }

        [Display(Name = "Actual Start")]
        [DataType(DataType.DateTime)]
        public DateTime? ActualStart { get; set; }

        [Display(Name = "Actual End")]
        [DataType(DataType.DateTime)]
        public DateTime? ActualEnd { get; set; }

        [Display(Name = "Duration (Hours)")]
        public decimal DurationHours { get; set; }

        [Display(Name = "Assigned To")]
        public int? AssignedToUserId { get; set; }

        [Display(Name = "Progress (%)")]
        public int ProgressPercent { get; set; }

        [Display(Name = "Predecessor Task")]
        public int? PredecessorTaskId { get; set; }

        [Display(Name = "Est. Cost")]
        [DataType(DataType.Currency)]
        public decimal? EstimatedCost { get; set; }

        [Display(Name = "Actual Cost")]
        [DataType(DataType.Currency)]
        public decimal? ActualCost { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        public int? EquipmentId { get; set; }

        [ForeignKey("ScheduleId")]
        public virtual PlantSchedule Schedule { get; set; }

        [ForeignKey("AssignedToUserId")]
        public virtual User AssignedTo { get; set; }

        [ForeignKey("EquipmentId")]
        public virtual Equipment Equipment { get; set; }
    }
}
