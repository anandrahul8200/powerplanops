using System.Collections.Generic;

namespace PowerPlantOps.Web.ViewModels
{
    /// <summary>
    /// Generic paged result wrapper for pagination support across all entities.
    /// </summary>
    /// <typeparam name="T">The entity type</typeparam>
    public class PagedResult<T>
    {
        /// <summary>
        /// The items for the current page.
        /// </summary>
        public IEnumerable<T> Items { get; set; }

        /// <summary>
        /// Total number of records matching the query.
        /// </summary>
        public int TotalCount { get; set; }

        /// <summary>
        /// Current page number (1-based).
        /// </summary>
        public int PageNumber { get; set; }

        /// <summary>
        /// Number of records per page.
        /// </summary>
        public int PageSize { get; set; }

        /// <summary>
        /// Total number of pages.
        /// </summary>
        public int TotalPages { get; set; }

        /// <summary>
        /// Indicates whether there is a previous page.
        /// </summary>
        public bool HasPreviousPage => PageNumber > 1;

        /// <summary>
        /// Indicates whether there is a next page.
        /// </summary>
        public bool HasNextPage => PageNumber < TotalPages;

        /// <summary>
        /// The first record number on the current page.
        /// </summary>
        public int FirstRecordOnPage => (PageNumber - 1) * PageSize + 1;

        /// <summary>
        /// The last record number on the current page.
        /// </summary>
        public int LastRecordOnPage => System.Math.Min(PageNumber * PageSize, TotalCount);

        public PagedResult()
        {
            Items = new List<T>();
        }
    }
}
