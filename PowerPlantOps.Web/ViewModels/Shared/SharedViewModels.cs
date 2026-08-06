using System;
using System.Collections.Generic;

namespace PowerPlantOps.Web.ViewModels
{
    public class AuditLogEntry
    {
        public DateTime ActionDate { get; set; }
        public string Action { get; set; }
        public string UserName { get; set; }
        public string Details { get; set; }
        public string EntityType { get; set; }
        public int EntityId { get; set; }
    }

    public class RelatedItem
    {
        public string Type { get; set; }
        public int Id { get; set; }
        public string Title { get; set; }
        public string Status { get; set; }
        public DateTime? Date { get; set; }
        public string Url { get; set; }
    }

    public class ChartDataPoint
    {
        public string Label { get; set; }
        public decimal Value { get; set; }
        public string Color { get; set; }
        public string Category { get; set; }
        public DateTime? Date { get; set; }
    }

    public class ColumnOption
    {
        public string Name { get; set; }
        public string DisplayName { get; set; }
        public bool IsSelected { get; set; }
        public bool IsRequired { get; set; }
    }

    public class DashboardSummaryWidget
    {
        public string Title { get; set; }
        public string Value { get; set; }
        public string Icon { get; set; }
        public string CssClass { get; set; }
        public string TrendDirection { get; set; }
        public decimal? TrendPercent { get; set; }
        public string Url { get; set; }
    }

    public class NotificationViewModel
    {
        public int NotificationId { get; set; }
        public string Title { get; set; }
        public string Message { get; set; }
        public string Type { get; set; }
        public string Priority { get; set; }
        public DateTime CreatedDate { get; set; }
        public bool IsRead { get; set; }
        public string ActionUrl { get; set; }
        public string TimeAgo { get; set; }
    }

    public class SearchResultViewModel
    {
        public string EntityType { get; set; }
        public int EntityId { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string Status { get; set; }
        public DateTime? Date { get; set; }
        public string Url { get; set; }
        public decimal Relevance { get; set; }
    }

    public class GlobalSearchViewModel
    {
        public string SearchTerm { get; set; }
        public int TotalResults { get; set; }
        public IEnumerable<SearchResultViewModel> Results { get; set; }
        public Dictionary<string, int> ResultsByType { get; set; }

        public GlobalSearchViewModel()
        {
            Results = new List<SearchResultViewModel>();
            ResultsByType = new Dictionary<string, int>();
        }
    }
}
