using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Workforce
{
    [Table("EmployeeShifts")]
    public class EmployeeShift
    {
        [Key]
        public int ShiftId { get; set; }

        [Required]
        public int EmployeeId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Shift Type")]
        public string ShiftType { get; set; }

        [Required]
        [Display(Name = "Shift Date")]
        [DataType(DataType.Date)]
        public DateTime ShiftDate { get; set; }

        [Required]
        [Display(Name = "Start Time")]
        [DataType(DataType.Time)]
        public TimeSpan StartTime { get; set; }

        [Required]
        [Display(Name = "End Time")]
        [DataType(DataType.Time)]
        public TimeSpan EndTime { get; set; }

        [Display(Name = "Break Duration (minutes)")]
        public int BreakDurationMinutes { get; set; }

        [Display(Name = "Actual Start Time")]
        [DataType(DataType.Time)]
        public TimeSpan? ActualStartTime { get; set; }

        [Display(Name = "Actual End Time")]
        [DataType(DataType.Time)]
        public TimeSpan? ActualEndTime { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(100)]
        [Display(Name = "Area Assignment")]
        public string AreaAssignment { get; set; }

        [Display(Name = "Is Overtime")]
        public bool IsOvertime { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        public int PlantId { get; set; }

        [ForeignKey("EmployeeId")]
        public virtual Employee Employee { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }
    }
}
