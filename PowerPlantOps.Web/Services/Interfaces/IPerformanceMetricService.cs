using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Analytics;
using PowerPlantOps.Web.ViewModels.Analytics;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for PerformanceMetric business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IPerformanceMetricService : IDisposable
    {
        /// <summary>
        /// Gets all PerformanceMetric records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of PerformanceMetric records</returns>
        IEnumerable<PerformanceMetric> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single PerformanceMetric by its identifier.
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
        /// <returns>The PerformanceMetric entity or null if not found</returns>
        PerformanceMetric GetById(int id);

        /// <summary>
        /// Creates a new PerformanceMetric record.
        /// </summary>
        /// <param name="entity">The PerformanceMetric to create</param>
        /// <returns>The created PerformanceMetric with its new ID</returns>
        PerformanceMetric Create(PerformanceMetric entity);

        /// <summary>
        /// Updates an existing PerformanceMetric record.
        /// </summary>
        /// <param name="entity">The PerformanceMetric with updated values</param>
        /// <returns>The updated PerformanceMetric</returns>
        PerformanceMetric Update(PerformanceMetric entity);

        /// <summary>
        /// Soft-deletes a PerformanceMetric record.
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of PerformanceMetric records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches PerformanceMetric records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching PerformanceMetric records</returns>
        IEnumerable<PerformanceMetric> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets PerformanceMetric records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<PerformanceMetric> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a PerformanceMetric entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(PerformanceMetric entity);

        /// <summary>
        /// Gets paged results for PerformanceMetric.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of PerformanceMetric records</returns>
        PagedResult<PerformanceMetric> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports PerformanceMetric records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<PerformanceMetric> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a PerformanceMetric with the given ID exists.
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for PerformanceMetric records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
