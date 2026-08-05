using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Scheduling
{
    [Table("PlantSchedules")]
    public class PlantSchedule
    {
        [Key]
        public int ScheduleId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Schedule Number")]
        public string ScheduleNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Schedule Type")]
        public string ScheduleType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        public int PlantId { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.DateTime)]
        public DateTime StartDate { get; set; }

        [Display(Name = "End Date")]
        [DataType(DataType.DateTime)]
        public DateTime EndDate { get; set; }

        [Display(Name = "Target Output (MW)")]
        public decimal? TargetOutputMW { get; set; }

        [Display(Name = "Planned Downtime (Hours)")]
        public decimal PlannedDowntimeHours { get; set; }

        [Display(Name = "Priority")]
        [StringLength(50)]
        public string Priority { get; set; }

        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [StringLength(1000)]
        [Display(Name = "Constraints")]
        public string Constraints { get; set; }

        [Display(Name = "Created By")]
        public int CreatedByUserId { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        [ForeignKey("CreatedByUserId")]
        public virtual User CreatedBy { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        public virtual ICollection<ScheduleTask> Tasks { get; set; }

        public PlantSchedule()
        {
            Tasks = new HashSet<ScheduleTask>();
            CreatedDate = DateTime.Now;
        }
    }
}
