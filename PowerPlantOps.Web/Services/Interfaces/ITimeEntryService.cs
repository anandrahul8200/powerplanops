using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for TimeEntry business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ITimeEntryService : IDisposable
    {
        /// <summary>
        /// Gets all TimeEntry records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of TimeEntry records</returns>
        IEnumerable<TimeEntry> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single TimeEntry by its identifier.
        /// </summary>
        /// <param name="id">The TimeEntry identifier</param>
        /// <returns>The TimeEntry entity or null if not found</returns>
        TimeEntry GetById(int id);

        /// <summary>
        /// Creates a new TimeEntry record.
        /// </summary>
        /// <param name="entity">The TimeEntry to create</param>
        /// <returns>The created TimeEntry with its new ID</returns>
        TimeEntry Create(TimeEntry entity);

        /// <summary>
        /// Updates an existing TimeEntry record.
        /// </summary>
        /// <param name="entity">The TimeEntry with updated values</param>
        /// <returns>The updated TimeEntry</returns>
        TimeEntry Update(TimeEntry entity);

        /// <summary>
        /// Soft-deletes a TimeEntry record.
        /// </summary>
        /// <param name="id">The TimeEntry identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of TimeEntry records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches TimeEntry records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching TimeEntry records</returns>
        IEnumerable<TimeEntry> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets TimeEntry records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<TimeEntry> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a TimeEntry entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(TimeEntry entity);

        /// <summary>
        /// Gets paged results for TimeEntry.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of TimeEntry records</returns>
        PagedResult<TimeEntry> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports TimeEntry records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<TimeEntry> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a TimeEntry with the given ID exists.
        /// </summary>
        /// <param name="id">The TimeEntry identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for TimeEntry records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
