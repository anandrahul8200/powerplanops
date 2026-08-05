using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Documents
{
    [Table("Documents")]
    public class Document
    {
        [Key]
        public int DocumentId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Document Number")]
        public string DocumentNumber { get; set; }

        [Required]
        [StringLength(200)]
        [Display(Name = "Title")]
        public string Title { get; set; }

        [StringLength(2000)]
        [Display(Name = "Description")]
        public string Description { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Document Type")]
        public string DocumentType { get; set; }

        [Required]
        [StringLength(100)]
        [Display(Name = "Category")]
        public string Category { get; set; }

        [StringLength(100)]
        [Display(Name = "Sub-Category")]
        public string SubCategory { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        [Required]
        [StringLength(20)]
        [Display(Name = "Version")]
        public string Version { get; set; }

        [StringLength(500)]
        [Display(Name = "File Path")]
        public string FilePath { get; set; }

        [StringLength(255)]
        [Display(Name = "File Name")]
        public string FileName { get; set; }

        [StringLength(50)]
        [Display(Name = "File Extension")]
        public string FileExtension { get; set; }

        [Display(Name = "File Size (KB)")]
        public long? FileSizeKB { get; set; }

        [Display(Name = "Owner")]
        public int OwnerUserId { get; set; }

        [Display(Name = "Review Date")]
        [DataType(DataType.Date)]
        public DateTime? ReviewDate { get; set; }

        [Display(Name = "Expiry Date")]
        [DataType(DataType.Date)]
        public DateTime? ExpiryDate { get; set; }

        [Display(Name = "Is Controlled")]
        public bool IsControlled { get; set; }

        [Display(Name = "Is Confidential")]
        public bool IsConfidential { get; set; }

        [Display(Name = "Retention Years")]
        public int? RetentionYears { get; set; }

        [StringLength(500)]
        [Display(Name = "Keywords")]
        public string Keywords { get; set; }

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

        public virtual ICollection<DocumentRevision> Revisions { get; set; }

        public Document()
        {
            Revisions = new HashSet<DocumentRevision>();
            CreatedDate = DateTime.Now;
        }
    }
}
