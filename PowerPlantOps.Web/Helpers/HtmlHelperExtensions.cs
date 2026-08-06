using System;
using System.Collections.Generic;
using System.Linq.Expressions;
using System.Text;
using System.Web;
using System.Web.Mvc;
using System.Web.Mvc.Html;

namespace PowerPlantOps.Web.Helpers
{
    /// <summary>
    /// Custom HTML helper extensions for the PowerPlantOps application.
    /// Provides reusable UI components following Bootstrap 3 patterns.
    /// </summary>
    public static class HtmlHelperExtensions
    {
        /// <summary>
        /// Renders a Bootstrap status badge with contextual colors.
        /// </summary>
        /// <param name="helper">The HTML helper</param>
        /// <param name="status">The status text</param>
        /// <returns>A Bootstrap label element with appropriate styling</returns>
        public static IHtmlString StatusBadge(this HtmlHelper helper, string status)
        {
            if (string.IsNullOrEmpty(status))
                return new HtmlString("<span class=\"label label-default\">Unknown</span>");

            string cssClass;
            switch (status.ToLower())
            {
                case "active":
                case "running":
                case "online":
                case "completed":
                case "compliant":
                case "approved":
                    cssClass = "label-success";
                    break;
                case "warning":
                case "pending":
                case "inprogress":
                case "in progress":
                case "scheduled":
                    cssClass = "label-warning";
                    break;
                case "critical":
                case "stopped":
                case "offline":
                case "overdue":
                case "violation":
                case "rejected":
                    cssClass = "label-danger";
                    break;
                case "maintenance":
                case "on hold":
                case "cancelled":
                    cssClass = "label-info";
                    break;
                default:
                    cssClass = "label-default";
                    break;
            }

            return new HtmlString(string.Format("<span class=\"label {0}\">{1}</span>", cssClass, HttpUtility.HtmlEncode(status)));
        }

        /// <summary>
        /// Renders a priority badge with contextual colors and icons.
        /// </summary>
        public static IHtmlString PriorityBadge(this HtmlHelper helper, string priority)
        {
            if (string.IsNullOrEmpty(priority))
                return new HtmlString("<span class=\"label label-default\">-</span>");

            string cssClass;
            string icon;
            switch (priority.ToLower())
            {
                case "critical":
                    cssClass = "label-danger";
                    icon = "glyphicon-exclamation-sign";
                    break;
                case "high":
                    cssClass = "label-warning";
                    icon = "glyphicon-arrow-up";
                    break;
                case "medium":
                    cssClass = "label-info";
                    icon = "glyphicon-minus";
                    break;
                case "low":
                    cssClass = "label-success";
                    icon = "glyphicon-arrow-down";
                    break;
                default:
                    cssClass = "label-default";
                    icon = "glyphicon-question-sign";
                    break;
            }

            return new HtmlString(string.Format(
                "<span class=\"label {0}\"><span class=\"glyphicon {1}\"></span> {2}</span>",
                cssClass, icon, HttpUtility.HtmlEncode(priority)));
        }

        /// <summary>
        /// Renders a sortable column header for tables.
        /// </summary>
        public static IHtmlString SortableHeader(this HtmlHelper helper, string displayText, string sortColumn, string currentSort, string currentDirection, string actionName = "Index")
        {
            var isCurrentSort = string.Equals(sortColumn, currentSort, StringComparison.OrdinalIgnoreCase);
            var newDirection = isCurrentSort && currentDirection == "asc" ? "desc" : "asc";
            var iconClass = isCurrentSort ? (currentDirection == "asc" ? "glyphicon-sort-by-attributes" : "glyphicon-sort-by-attributes-alt") : "glyphicon-sort";

            var sb = new StringBuilder();
            sb.AppendFormat("<a href=\"?sortBy={0}&sortDirection={1}\" class=\"{2}\">",
                HttpUtility.UrlEncode(sortColumn), newDirection, isCurrentSort ? "text-primary" : "");
            sb.Append(HttpUtility.HtmlEncode(displayText));
            sb.AppendFormat(" <span class=\"glyphicon {0}\"></span>", iconClass);
            sb.Append("</a>");

            return new HtmlString(sb.ToString());
        }

        /// <summary>
        /// Renders a progress bar.
        /// </summary>
        public static IHtmlString ProgressBar(this HtmlHelper helper, int percentage, string contextClass = "primary")
        {
            percentage = Math.Max(0, Math.Min(100, percentage));
            var sb = new StringBuilder();
            sb.AppendFormat("<div class=\"progress\" style=\"margin-bottom: 0;\">");
            sb.AppendFormat("<div class=\"progress-bar progress-bar-{0}\" role=\"progressbar\" style=\"width: {1}%;\" aria-valuenow=\"{1}\" aria-valuemin=\"0\" aria-valuemax=\"100\">",
                contextClass, percentage);
            sb.AppendFormat("{0}%</div></div>", percentage);
            return new HtmlString(sb.ToString());
        }

        /// <summary>
        /// Renders a date with relative time display (e.g., "2 days ago").
        /// </summary>
        public static IHtmlString RelativeDate(this HtmlHelper helper, DateTime? date)
        {
            if (!date.HasValue)
                return new HtmlString("<span class=\"text-muted\">-</span>");

            var diff = DateTime.Now - date.Value;
            string relativeText;

            if (diff.TotalMinutes < 1) relativeText = "Just now";
            else if (diff.TotalHours < 1) relativeText = string.Format("{0} min ago", (int)diff.TotalMinutes);
            else if (diff.TotalDays < 1) relativeText = string.Format("{0} hours ago", (int)diff.TotalHours);
            else if (diff.TotalDays < 30) relativeText = string.Format("{0} days ago", (int)diff.TotalDays);
            else relativeText = date.Value.ToString("MMM dd, yyyy");

            return new HtmlString(string.Format(
                "<span title=\"{0}\">{1}</span>",
                date.Value.ToString("yyyy-MM-dd HH:mm:ss"),
                HttpUtility.HtmlEncode(relativeText)));
        }

        /// <summary>
        /// Renders a confirmation delete button.
        /// </summary>
        public static IHtmlString DeleteButton(this HtmlHelper helper, string deleteUrl, string itemName = "this item")
        {
            return new HtmlString(string.Format(
                "<a href=\"{0}\" class=\"btn btn-danger btn-xs\" onclick=\"return confirm('Are you sure you want to delete {1}?');\" title=\"Delete\"><span class=\"glyphicon glyphicon-trash\"></span></a>",
                HttpUtility.HtmlAttributeEncode(deleteUrl),
                HttpUtility.HtmlAttributeEncode(itemName)));
        }

        /// <summary>
        /// Renders a currency value with proper formatting.
        /// </summary>
        public static IHtmlString Currency(this HtmlHelper helper, decimal? value, string currencySymbol = "$")
        {
            if (!value.HasValue)
                return new HtmlString("<span class=\"text-muted\">-</span>");

            var cssClass = value.Value < 0 ? "text-danger" : "";
            return new HtmlString(string.Format(
                "<span class=\"{0}\">{1}{2:N2}</span>",
                cssClass, currencySymbol, value.Value));
        }

        /// <summary>
        /// Renders a boolean value as Yes/No with icon.
        /// </summary>
        public static IHtmlString YesNo(this HtmlHelper helper, bool value)
        {
            if (value)
                return new HtmlString("<span class=\"text-success\"><span class=\"glyphicon glyphicon-ok\"></span> Yes</span>");
            else
                return new HtmlString("<span class=\"text-muted\"><span class=\"glyphicon glyphicon-remove\"></span> No</span>");
        }

        /// <summary>
        /// Renders a truncated text with tooltip for full content.
        /// </summary>
        public static IHtmlString TruncatedText(this HtmlHelper helper, string text, int maxLength = 50)
        {
            if (string.IsNullOrEmpty(text))
                return new HtmlString("<span class=\"text-muted\"><em>-</em></span>");

            if (text.Length <= maxLength)
                return new HtmlString(HttpUtility.HtmlEncode(text));

            var truncated = text.Substring(0, maxLength) + "...";
            return new HtmlString(string.Format(
                "<span title=\"{0}\">{1}</span>",
                HttpUtility.HtmlAttributeEncode(text),
                HttpUtility.HtmlEncode(truncated)));
        }

        /// <summary>
        /// Renders an info card with title, value, and optional icon.
        /// </summary>
        public static IHtmlString InfoCard(this HtmlHelper helper, string title, object value, string icon = "glyphicon-info-sign", string contextClass = "primary")
        {
            var sb = new StringBuilder();
            sb.AppendFormat("<div class=\"panel panel-{0}\">", contextClass);
            sb.Append("<div class=\"panel-body text-center\">");
            sb.AppendFormat("<h2><span class=\"glyphicon {0}\"></span></h2>", icon);
            sb.AppendFormat("<h3>{0}</h3>", HttpUtility.HtmlEncode(value?.ToString() ?? "0"));
            sb.AppendFormat("<p class=\"text-muted\">{0}</p>", HttpUtility.HtmlEncode(title));
            sb.Append("</div></div>");
            return new HtmlString(sb.ToString());
        }
    }
}
