using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for SafetyPermit business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ISafetyPermitService : IDisposable
    {
        /// <summary>
        /// Gets all SafetyPermit records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of SafetyPermit records</returns>
        IEnumerable<SafetyPermit> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single SafetyPermit by its identifier.
        /// </summary>
        /// <param name="id">The SafetyPermit identifier</param>
        /// <returns>The SafetyPermit entity or null if not found</returns>
        SafetyPermit GetById(int id);

        /// <summary>
        /// Creates a new SafetyPermit record.
        /// </summary>
        /// <param name="entity">The SafetyPermit to create</param>
        /// <returns>The created SafetyPermit with its new ID</returns>
        SafetyPermit Create(SafetyPermit entity);

        /// <summary>
        /// Updates an existing SafetyPermit record.
        /// </summary>
        /// <param name="entity">The SafetyPermit with updated values</param>
        /// <returns>The updated SafetyPermit</returns>
        SafetyPermit Update(SafetyPermit entity);

        /// <summary>
        /// Soft-deletes a SafetyPermit record.
        /// </summary>
        /// <param name="id">The SafetyPermit identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of SafetyPermit records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches SafetyPermit records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching SafetyPermit records</returns>
        IEnumerable<SafetyPermit> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets SafetyPermit records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<SafetyPermit> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a SafetyPermit entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(SafetyPermit entity);

        /// <summary>
        /// Gets paged results for SafetyPermit.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of SafetyPermit records</returns>
        PagedResult<SafetyPermit> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports SafetyPermit records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<SafetyPermit> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a SafetyPermit with the given ID exists.
        /// </summary>
        /// <param name="id">The SafetyPermit identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for SafetyPermit records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
