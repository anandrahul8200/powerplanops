using System;

namespace PowerPlantOps.Web.Extensions
{
    /// <summary>
    /// Extension methods for DateTime operations commonly used across the application.
    /// </summary>
    public static class DateTimeExtensions
    {
        /// <summary>
        /// Gets the start of the day (00:00:00).
        /// </summary>
        public static DateTime StartOfDay(this DateTime date)
        {
            return date.Date;
        }

        /// <summary>
        /// Gets the end of the day (23:59:59.999).
        /// </summary>
        public static DateTime EndOfDay(this DateTime date)
        {
            return date.Date.AddDays(1).AddMilliseconds(-1);
        }

        /// <summary>
        /// Gets the start of the week (Monday).
        /// </summary>
        public static DateTime StartOfWeek(this DateTime date)
        {
            int diff = (7 + (date.DayOfWeek - DayOfWeek.Monday)) % 7;
            return date.AddDays(-diff).Date;
        }

        /// <summary>
        /// Gets the start of the month.
        /// </summary>
        public static DateTime StartOfMonth(this DateTime date)
        {
            return new DateTime(date.Year, date.Month, 1);
        }

        /// <summary>
        /// Gets the end of the month.
        /// </summary>
        public static DateTime EndOfMonth(this DateTime date)
        {
            return new DateTime(date.Year, date.Month, DateTime.DaysInMonth(date.Year, date.Month)).EndOfDay();
        }

        /// <summary>
        /// Checks if the date is a business day (Mon-Fri).
        /// </summary>
        public static bool IsBusinessDay(this DateTime date)
        {
            return date.DayOfWeek != DayOfWeek.Saturday && date.DayOfWeek != DayOfWeek.Sunday;
        }

        /// <summary>
        /// Gets the number of business days between two dates.
        /// </summary>
        public static int BusinessDaysUntil(this DateTime startDate, DateTime endDate)
        {
            int count = 0;
            var current = startDate.Date;
            while (current <= endDate.Date)
            {
                if (current.IsBusinessDay()) count++;
                current = current.AddDays(1);
            }
            return count;
        }

        /// <summary>
        /// Returns a friendly relative time string (e.g., "2 hours ago").
        /// </summary>
        public static string ToRelativeTime(this DateTime date)
        {
            var diff = DateTime.Now - date;

            if (diff.TotalSeconds < 60) return "just now";
            if (diff.TotalMinutes < 60) return string.Format("{0} minute{1} ago", (int)diff.TotalMinutes, diff.TotalMinutes >= 2 ? "s" : "");
            if (diff.TotalHours < 24) return string.Format("{0} hour{1} ago", (int)diff.TotalHours, diff.TotalHours >= 2 ? "s" : "");
            if (diff.TotalDays < 7) return string.Format("{0} day{1} ago", (int)diff.TotalDays, diff.TotalDays >= 2 ? "s" : "");
            if (diff.TotalDays < 30) return string.Format("{0} week{1} ago", (int)(diff.TotalDays / 7), diff.TotalDays / 7 >= 2 ? "s" : "");
            if (diff.TotalDays < 365) return string.Format("{0} month{1} ago", (int)(diff.TotalDays / 30), diff.TotalDays / 30 >= 2 ? "s" : "");
            return string.Format("{0} year{1} ago", (int)(diff.TotalDays / 365), diff.TotalDays / 365 >= 2 ? "s" : "");
        }

        /// <summary>
        /// Checks if a date is overdue (past due date).
        /// </summary>
        public static bool IsOverdue(this DateTime dueDate)
        {
            return dueDate < DateTime.Now;
        }

        /// <summary>
        /// Checks if a date is within a specified number of days from now.
        /// </summary>
        public static bool IsWithinDays(this DateTime date, int days)
        {
            return date <= DateTime.Now.AddDays(days) && date >= DateTime.Now;
        }

        /// <summary>
        /// Gets the fiscal year for a date (assuming fiscal year starts in July).
        /// </summary>
        public static int GetFiscalYear(this DateTime date, int fiscalYearStartMonth = 7)
        {
            return date.Month >= fiscalYearStartMonth ? date.Year + 1 : date.Year;
        }

        /// <summary>
        /// Gets the quarter number for a date.
        /// </summary>
        public static int GetQuarter(this DateTime date)
        {
            return (date.Month + 2) / 3;
        }
    }
}
