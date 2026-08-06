using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Financial
{
    [Table("Invoices")]
    public class Invoice
    {
        [Key]
        public int InvoiceId { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Invoice Number")]
        public string InvoiceNumber { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Invoice Type")]
        public string InvoiceType { get; set; }

        [Required]
        [StringLength(50)]
        [Display(Name = "Status")]
        public string Status { get; set; }

        public int? VendorId { get; set; }

        public int? PurchaseOrderId { get; set; }

        [Display(Name = "Invoice Date")]
        [DataType(DataType.Date)]
        public DateTime InvoiceDate { get; set; }

        [Display(Name = "Due Date")]
        [DataType(DataType.Date)]
        public DateTime DueDate { get; set; }

        [Display(Name = "Payment Date")]
        [DataType(DataType.Date)]
        public DateTime? PaymentDate { get; set; }

        [Display(Name = "Subtotal")]
        [DataType(DataType.Currency)]
        public decimal Subtotal { get; set; }

        [Display(Name = "Tax Amount")]
        [DataType(DataType.Currency)]
        public decimal TaxAmount { get; set; }

        [Display(Name = "Total Amount")]
        [DataType(DataType.Currency)]
        public decimal TotalAmount { get; set; }

        [Display(Name = "Amount Paid")]
        [DataType(DataType.Currency)]
        public decimal AmountPaid { get; set; }

        [Display(Name = "Balance Due")]
        [DataType(DataType.Currency)]
        public decimal BalanceDue { get; set; }

        [StringLength(50)]
        [Display(Name = "Currency")]
        public string Currency { get; set; }

        [StringLength(50)]
        [Display(Name = "Payment Method")]
        public string PaymentMethod { get; set; }

        [StringLength(50)]
        [Display(Name = "Payment Reference")]
        public string PaymentReference { get; set; }

        [StringLength(2000)]
        [Display(Name = "Notes")]
        public string Notes { get; set; }

        [Display(Name = "Approved By")]
        public int? ApprovedByUserId { get; set; }

        public int PlantId { get; set; }

        [Display(Name = "Created Date")]
        [DataType(DataType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [ForeignKey("VendorId")]
        public virtual Vendors.Vendor Vendor { get; set; }

        [ForeignKey("ApprovedByUserId")]
        public virtual User ApprovedBy { get; set; }

        [ForeignKey("PlantId")]
        public virtual Plant Plant { get; set; }

        public virtual ICollection<InvoiceLineItem> LineItems { get; set; }

        public Invoice()
        {
            LineItems = new HashSet<InvoiceLineItem>();
            CreatedDate = DateTime.Now;
        }
    }
}
