using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Analytics
{
    [Table("KPIWidgets")]
    public class KPIWidget
    {
        [Key]
        public int WidgetId { get; set; }

        [Required]
        public int DashboardId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Widget Title")]
        public string Title { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Widget Type")]
        public string WidgetType { get; set; }

        [StringLength(100)]
        [Display(Name = "Data Source")]
        public string DataSource { get; set; }

        [StringLength(50)]
        [Display(Name = "Chart Type")]
        public string ChartType { get; set; }

        [Display(Name = "Position X")]
        public int PositionX { get; set; }

        [Display(Name = "Position Y")]
        public int PositionY { get; set; }

        [Display(Name = "Width")]
        public int Width { get; set; }

        [Display(Name = "Height")]
        public int Height { get; set; }

        [StringLength(2000)]
        [Display(Name = "Configuration JSON")]
        public string ConfigurationJson { get; set; }

        [Display(Name = "Sort Order")]
        public int SortOrder { get; set; }

        [ForeignKey("DashboardId")]
        public virtual KPIDashboard Dashboard { get; set; }
    }
}
