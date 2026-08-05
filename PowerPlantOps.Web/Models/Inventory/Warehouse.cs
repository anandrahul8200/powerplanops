using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Inventory
{
    [Table("Warehouses")]
    public class Warehouse
    {
        [Key]
        public int WarehouseId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Warehouse Name")]
        public string Name { get; set; }

        [StringLength(20)]
        [Display(Name = "Warehouse Code")]
        public string Code { get; set; }

        [StringLength(500)]
        [Display(Name = "Address")]
        public string Address { get; set; }

        public int PlantId { get; set; }

        [StringLength(100)]
        [Display(Name = "Manager Name")]
        public string ManagerName { get; set; }

        [StringLength(20)]
        [Display(Name = "Contact Phone")]
        public string ContactPhone { get; set; }

        [Display(Name = "Total Capacity")]
        public int TotalCapacity { get; set; }

        [Display(Name = "Used Capacity")]
        public int UsedCapacity { get; set; }

        [Display(Name = "Is Active")]
        public bool IsActive { get; set; }

        [StringLength(500)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<SparePart> SpareParts { get; set; }

        public Warehouse()
        {
            SpareParts = new HashSet<SparePart>();
            IsActive = true;
            CreatedDate = DateTime.Now;
        }
    }
}
