using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for SafetyAction business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ISafetyActionService : IDisposable
    {
        /// <summary>
        /// Gets all SafetyAction records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of SafetyAction records</returns>
        IEnumerable<SafetyAction> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single SafetyAction by its identifier.
        /// </summary>
        /// <param name="id">The SafetyAction identifier</param>
        /// <returns>The SafetyAction entity or null if not found</returns>
        SafetyAction GetById(int id);

        /// <summary>
        /// Creates a new SafetyAction record.
        /// </summary>
        /// <param name="entity">The SafetyAction to create</param>
        /// <returns>The created SafetyAction with its new ID</returns>
        SafetyAction Create(SafetyAction entity);

        /// <summary>
        /// Updates an existing SafetyAction record.
        /// </summary>
        /// <param name="entity">The SafetyAction with updated values</param>
        /// <returns>The updated SafetyAction</returns>
        SafetyAction Update(SafetyAction entity);

        /// <summary>
        /// Soft-deletes a SafetyAction record.
        /// </summary>
        /// <param name="id">The SafetyAction identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of SafetyAction records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches SafetyAction records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching SafetyAction records</returns>
        IEnumerable<SafetyAction> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets SafetyAction records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<SafetyAction> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a SafetyAction entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(SafetyAction entity);

        /// <summary>
        /// Gets paged results for SafetyAction.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of SafetyAction records</returns>
        PagedResult<SafetyAction> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports SafetyAction records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<SafetyAction> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a SafetyAction with the given ID exists.
        /// </summary>
        /// <param name="id">The SafetyAction identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for SafetyAction records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
