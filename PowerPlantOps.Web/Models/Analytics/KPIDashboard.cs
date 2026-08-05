using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Analytics
{
    [Table("KPIDashboards")]
    public class KPIDashboard
    {
        [Key]
        public int DashboardId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Dashboard Name")]
        public string Name { get; set; }

        [StringLength(500)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Display(Name = "Owner")]
        public int OwnerUserId { get; set; }

        [Display(Name = "Is Public")]
        public bool IsPublic { get; set; }

        [Display(Name = "Is Default")]
        public bool IsDefault { get; set; }

        [StringLength(50)]
        [Display(Name = "Layout")]
        public string Layout { get; set; }

        [Display(Name = "Refresh Interval (seconds)")]
        public int? RefreshIntervalSeconds { get; set; }

        public int? PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        [DataType(DataType.DateTime)]
        public DateTime? ModifiedDate { get; set; }

        [ForeignKey("OwnerUserId")]
        public virtual User Owner { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<KPIWidget> Widgets { get; set; }

        public KPIDashboard()
        {
            Widgets = new HashSet<KPIWidget>();
            CreatedDate = DateTime.Now;
        }
    }
}
