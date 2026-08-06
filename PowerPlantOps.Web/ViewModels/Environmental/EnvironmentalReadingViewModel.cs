using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Web.Mvc;
using PowerPlantOps.Web.Models.Environmental;

namespace PowerPlantOps.Web.ViewModels.Environmental
{
    /// <summary>
    /// View model for EnvironmentalReading index/list page with filtering and pagination support.
    /// </summary>
    public class EnvironmentalReadingIndexViewModel
    {
        public IEnumerable<EnvironmentalReading> Items { get; set; }
        public int TotalCount { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int TotalPages { get; set; }
        public string CurrentStatus { get; set; }
        public int? CurrentPlantId { get; set; }
        public string SearchTerm { get; set; }
        public string SortBy { get; set; }
        public string SortDirection { get; set; }
        public SelectList PlantOptions { get; set; }
        public SelectList StatusOptions { get; set; }
        public Dictionary<string, int> StatusCounts { get; set; }
        public DateTime? FilterStartDate { get; set; }
        public DateTime? FilterEndDate { get; set; }

        public EnvironmentalReadingIndexViewModel()
        {
            Items = new List<EnvironmentalReading>();
            StatusCounts = new Dictionary<string, int>();
            PageNumber = 1;
            PageSize = 20;
            SortDirection = "desc";
        }

        public bool HasPreviousPage => PageNumber > 1;
        public bool HasNextPage => PageNumber < TotalPages;
        public int FirstRecord => (PageNumber - 1) * PageSize + 1;
        public int LastRecord => Math.Min(PageNumber * PageSize, TotalCount);
    }

    /// <summary>
    /// View model for creating a new EnvironmentalReading.
    /// </summary>
    public class EnvironmentalReadingCreateViewModel
    {
        [Required(ErrorMessage = "Plant selection is required.")]
        [Display(Name = "Plant")]
        public int PlantId { get; set; }

        [Required(ErrorMessage = "Status is required.")]
        [Display(Name = "Status")]
        [StringLength(50)]
        public string Status { get; set; }

        [Display(Name = "Priority")]
        [StringLength(50)]
        public string Priority { get; set; }

        [Display(Name = "Title")]
        [StringLength(200)]
        public string Title { get; set; }

        [Display(Name = "Description")]
        [StringLength(4000)]
        [DataType(DataType.MultilineText)]
        public string Description { get; set; }

        [Display(Name = "Notes")]
        [StringLength(2000)]
        [DataType(DataType.MultilineText)]
        public string Notes { get; set; }

        [Display(Name = "Due Date")]
        [DataType(DataType.Date)]
        public DateTime? DueDate { get; set; }

        [Display(Name = "Assigned To")]
        public int? AssignedToUserId { get; set; }

        [Display(Name = "Category")]
        [StringLength(100)]
        public string Category { get; set; }

        [Display(Name = "Location")]
        [StringLength(100)]
        public string Location { get; set; }

        // Dropdown options
        public SelectList PlantOptions { get; set; }
        public SelectList StatusOptions { get; set; }
        public SelectList PriorityOptions { get; set; }
        public SelectList UserOptions { get; set; }
        public SelectList CategoryOptions { get; set; }

        public EnvironmentalReadingCreateViewModel()
        {
            Status = "Active";
            Priority = "Medium";
        }
    }

    /// <summary>
    /// View model for editing an existing EnvironmentalReading.
    /// </summary>
    public class EnvironmentalReadingEditViewModel : EnvironmentalReadingCreateViewModel
    {
        [Required]
        public int Id { get; set; }

        [Display(Name = "Created Date")]
        public DateTime CreatedDate { get; set; }

        [Display(Name = "Modified Date")]
        public DateTime? ModifiedDate { get; set; }

        [Display(Name = "Created By")]
        public string CreatedByName { get; set; }

        [Display(Name = "Last Modified By")]
        public string ModifiedByName { get; set; }

        public bool IsModified => ModifiedDate.HasValue;
    }

    /// <summary>
    /// View model for EnvironmentalReading details page with related data.
    /// </summary>
    public class EnvironmentalReadingDetailsViewModel
    {
        public EnvironmentalReading Entity { get; set; }
        public string PlantName { get; set; }
        public string AssignedToName { get; set; }
        public string CreatedByName { get; set; }
        public int RelatedRecordCount { get; set; }
        public IEnumerable<AuditLogEntry> AuditHistory { get; set; }
        public IEnumerable<RelatedItem> RelatedItems { get; set; }
        public Dictionary<string, object> Statistics { get; set; }

        public EnvironmentalReadingDetailsViewModel()
        {
            AuditHistory = new List<AuditLogEntry>();
            RelatedItems = new List<RelatedItem>();
            Statistics = new Dictionary<string, object>();
        }
    }

    /// <summary>
    /// View model for EnvironmentalReading dashboard/summary view.
    /// </summary>
    public class EnvironmentalReadingDashboardViewModel
    {
        public int TotalCount { get; set; }
        public int ActiveCount { get; set; }
        public int PendingCount { get; set; }
        public int CompletedCount { get; set; }
        public int OverdueCount { get; set; }
        public int CriticalCount { get; set; }
        public decimal CompletionRate { get; set; }
        public string MostCommonStatus { get; set; }
        public DateTime? LastActivity { get; set; }
        public int? SelectedPlantId { get; set; }
        public string SelectedPeriod { get; set; }
        public SelectList PlantOptions { get; set; }
        public SelectList PeriodOptions { get; set; }
        public IEnumerable<ChartDataPoint> TrendData { get; set; }
        public IEnumerable<ChartDataPoint> StatusDistribution { get; set; }
        public IEnumerable<EnvironmentalReading> RecentItems { get; set; }
        public IEnumerable<EnvironmentalReading> OverdueItems { get; set; }

        public EnvironmentalReadingDashboardViewModel()
        {
            TrendData = new List<ChartDataPoint>();
            StatusDistribution = new List<ChartDataPoint>();
            RecentItems = new List<EnvironmentalReading>();
            OverdueItems = new List<EnvironmentalReading>();
            SelectedPeriod = "Month";
        }
    }

    /// <summary>
    /// View model for EnvironmentalReading export/report configuration.
    /// </summary>
    public class EnvironmentalReadingExportViewModel
    {
        [Display(Name = "Export Format")]
        public string ExportFormat { get; set; }

        [Display(Name = "Start Date")]
        [DataType(DataType.Date)]
        public DateTime? StartDate { get; set; }

        [Display(Name = "End Date")]
        [DataType(DataType.Date)]
        public DateTime? EndDate { get; set; }

        [Display(Name = "Plant")]
        public int? PlantId { get; set; }

        [Display(Name = "Status Filter")]
        public string StatusFilter { get; set; }

        [Display(Name = "Include Inactive")]
        public bool IncludeInactive { get; set; }

        [Display(Name = "Columns to Include")]
        public List<string> SelectedColumns { get; set; }

        public SelectList PlantOptions { get; set; }
        public SelectList FormatOptions { get; set; }
        public List<ColumnOption> AvailableColumns { get; set; }

        public EnvironmentalReadingExportViewModel()
        {
            ExportFormat = "CSV";
            SelectedColumns = new List<string>();
            AvailableColumns = new List<ColumnOption>();
        }
    }
}
