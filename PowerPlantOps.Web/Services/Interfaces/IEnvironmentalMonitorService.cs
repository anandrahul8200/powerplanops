using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.ViewModels.Environmental;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for EnvironmentalMonitor business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IEnvironmentalMonitorService : IDisposable
    {
        /// <summary>
        /// Gets all EnvironmentalMonitor records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of EnvironmentalMonitor records</returns>
        IEnumerable<EnvironmentalMonitor> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single EnvironmentalMonitor by its identifier.
        /// </summary>
        /// <param name="id">The EnvironmentalMonitor identifier</param>
        /// <returns>The EnvironmentalMonitor entity or null if not found</returns>
        EnvironmentalMonitor GetById(int id);

        /// <summary>
        /// Creates a new EnvironmentalMonitor record.
        /// </summary>
        /// <param name="entity">The EnvironmentalMonitor to create</param>
        /// <returns>The created EnvironmentalMonitor with its new ID</returns>
        EnvironmentalMonitor Create(EnvironmentalMonitor entity);

        /// <summary>
        /// Updates an existing EnvironmentalMonitor record.
        /// </summary>
        /// <param name="entity">The EnvironmentalMonitor with updated values</param>
        /// <returns>The updated EnvironmentalMonitor</returns>
        EnvironmentalMonitor Update(EnvironmentalMonitor entity);

        /// <summary>
        /// Soft-deletes a EnvironmentalMonitor record.
        /// </summary>
        /// <param name="id">The EnvironmentalMonitor identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of EnvironmentalMonitor records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches EnvironmentalMonitor records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching EnvironmentalMonitor records</returns>
        IEnumerable<EnvironmentalMonitor> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets EnvironmentalMonitor records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<EnvironmentalMonitor> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a EnvironmentalMonitor entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(EnvironmentalMonitor entity);

        /// <summary>
        /// Gets paged results for EnvironmentalMonitor.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of EnvironmentalMonitor records</returns>
        PagedResult<EnvironmentalMonitor> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports EnvironmentalMonitor records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<EnvironmentalMonitor> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a EnvironmentalMonitor with the given ID exists.
        /// </summary>
        /// <param name="id">The EnvironmentalMonitor identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for EnvironmentalMonitor records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
