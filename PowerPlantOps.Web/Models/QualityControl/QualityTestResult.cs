using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.QualityControl
{
    [Table("QualityTestResults")]
    public class QualityTestResult
    {
        [Key]
        public int ResultId { get; set; }

        [Required]
        public int InspectionId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Test Parameter")]
        public string TestParameter { get; set; }

        [StringLength(30)]
        [Display(Name = "Unit of Measure")]
        public string UnitOfMeasure { get; set; }

        [Display(Name = "Specification Min")]
        public decimal? SpecificationMin { get; set; }

        [Display(Name = "Specification Max")]
        public decimal? SpecificationMax { get; set; }

        [Display(Name = "Actual Value")]
        public decimal? ActualValue { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Result")]
        public string Result { get; set; }

        [StringLength(500)]
        [Display(Name = "Comments")]
        public string Comments { get; set; }

        [Display(Name = "Test Date")]
        [DataType(DataType.DateTime)]
        public DateTime TestDate { get; set; }

        [ForeignKey("InspectionId")]
        public virtual QualityInspection Inspection { get; set; }
    }
}
