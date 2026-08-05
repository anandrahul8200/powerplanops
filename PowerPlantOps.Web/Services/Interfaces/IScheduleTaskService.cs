using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Scheduling;
using PowerPlantOps.Web.ViewModels.Scheduling;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for ScheduleTask business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IScheduleTaskService : IDisposable
    {
        /// <summary>
        /// Gets all ScheduleTask records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of ScheduleTask records</returns>
        IEnumerable<ScheduleTask> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single ScheduleTask by its identifier.
        /// </summary>
        /// <param name="id">The ScheduleTask identifier</param>
        /// <returns>The ScheduleTask entity or null if not found</returns>
        ScheduleTask GetById(int id);

        /// <summary>
        /// Creates a new ScheduleTask record.
        /// </summary>
        /// <param name="entity">The ScheduleTask to create</param>
        /// <returns>The created ScheduleTask with its new ID</returns>
        ScheduleTask Create(ScheduleTask entity);

        /// <summary>
        /// Updates an existing ScheduleTask record.
        /// </summary>
        /// <param name="entity">The ScheduleTask with updated values</param>
        /// <returns>The updated ScheduleTask</returns>
        ScheduleTask Update(ScheduleTask entity);

        /// <summary>
        /// Soft-deletes a ScheduleTask record.
        /// </summary>
        /// <param name="id">The ScheduleTask identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of ScheduleTask records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches ScheduleTask records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching ScheduleTask records</returns>
        IEnumerable<ScheduleTask> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets ScheduleTask records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<ScheduleTask> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a ScheduleTask entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(ScheduleTask entity);

        /// <summary>
        /// Gets paged results for ScheduleTask.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of ScheduleTask records</returns>
        PagedResult<ScheduleTask> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports ScheduleTask records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<ScheduleTask> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a ScheduleTask with the given ID exists.
        /// </summary>
        /// <param name="id">The ScheduleTask identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for ScheduleTask records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
