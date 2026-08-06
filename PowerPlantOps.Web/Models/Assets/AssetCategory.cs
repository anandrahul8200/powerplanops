using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Assets
{
    [Table("AssetCategories")]
    public class AssetCategory
    {
        [Key]
        public int CategoryId { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category Name")]
        public string Name { get; set; }

        [StringLength(20)]
        [Display(Name = "Category Code")]
        public string Code { get; set; }

        [StringLength(500)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        public int? ParentCategoryId { get; set; }

        [Display(Name = "Default Depreciation Method")]
        [StringLength(50)]
        public string DefaultDepreciationMethod { get; set; }

        [Display(Name = "Default Useful Life (Years)")]
        public int? DefaultUsefulLifeYears { get; set; }

        [Display(Name = "Is Active")]
        public bool IsActive { get; set; }

        [Display(Name = "Sort Order")]
        public int SortOrder { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("ParentCategoryId")]
        public virtual AssetCategory ParentCategory { get; set; }

        public virtual ICollection<AssetCategory> SubCategories { get; set; }
        public virtual ICollection<Asset> Assets { get; set; }

        public AssetCategory()
        {
            SubCategories = new HashSet<AssetCategory>();
            Assets = new HashSet<Asset>();
            IsActive = true;
            CreatedDate = DateTime.Now;
        }
    }
}
