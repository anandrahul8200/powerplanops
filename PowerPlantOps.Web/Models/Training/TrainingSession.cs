using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Training
{
    [Table("TrainingSessions")]
    public class TrainingSession
    {
        [Key]
        public int SessionId { get; set; }

        [Required]
        public int CourseId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Session Code")]
        public string SessionCode { get; set; }

        [Required]
        [Display(Name = "Start Date")]
        [DataType(DataType.DateTime)]
        public DateTime StartDate { get; set; }

        [Required]
        [Display(Name = "End Date")]
        [DataType(DataType.DateTime)]
        public DateTime EndDate { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [StringLength(200)]
        [Display(Name = "Location")]
        public string Location { get; set; }

        [StringLength(100)]
        [Display(Name = "Instructor")]
        public string Instructor { get; set; }

        public int? InstructorId { get; set; }

        [Display(Name = "Max Capacity")]
        public int MaxCapacity { get; set; }

        [Display(Name = "Enrolled Count")]
        public int EnrolledCount { get; set; }

        [Display(Name = "Completed Count")]
        public int CompletedCount { get; set; }

        [StringLength(1000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("CourseId")]
        public virtual TrainingCourse Course { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<TrainingRecord> TrainingRecords { get; set; }

        public TrainingSession()
        {
            TrainingRecords = new HashSet<TrainingRecord>();
            CreatedDate = DateTime.Now;
        }
    }
}
