using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Training
{
    [Table("TrainingCourses")]
    public class TrainingCourse
    {
        [Key]
        public int CourseId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Course Code")]
        public string CourseCode { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Course Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(4000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [StringLength(50)]
        [Display(Name = "Level")]
        public string Level { get; set; }

        [Display(Name = "Duration (Hours)")]
        public decimal DurationHours { get; set; }

        [Display(Name = "Max Participants")]
        public int MaxParticipants { get; set; }

        [StringLength(50)]
        [Display(Name = "Delivery Method")]
        public string DeliveryMethod { get; set; }

        [StringLength(200)]
        [Display(Name = "Provider")]
        public string Provider { get; set; }

        [Display(Name = "Cost Per Person")]
        [DataType(DataType.Currency)]
        public decimal? CostPerPerson { get; set; }

        [Display(Name = "Is Mandatory")]
        public bool IsMandatory { get; set; }

        [Display(Name = "Recertification Required")]
        public bool RecertificationRequired { get; set; }

        [Display(Name = "Recertification Period (Months)")]
        public int? RecertificationMonths { get; set; }

        [StringLength(2000)]
        [Display(Name = "Prerequisites")]
        public string Prerequisites { get; set; }

        [StringLength(2000)]
        [Display(Name = "Learning Objectives")]
        public string LearningObjectives { get; set; }

        [Display(Name = "Passing Score (%)")]
        public decimal? PassingScore { get; set; }

        [Display(Name = "Is Active")]
        public bool IsActive { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        public virtual ICollection<TrainingSession> Sessions { get; set; }
        public virtual ICollection<TrainingRecord> TrainingRecords { get; set; }

        public TrainingCourse()
        {
            Sessions = new HashSet<TrainingSession>();
            TrainingRecords = new HashSet<TrainingRecord>();
            IsActive = true;
            CreatedDate = DateTime.Now;
        }
    }
}
