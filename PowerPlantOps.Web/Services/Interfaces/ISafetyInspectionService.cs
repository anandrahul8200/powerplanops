using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for SafetyInspection business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ISafetyInspectionService : IDisposable
    {
        /// <summary>
        /// Gets all SafetyInspection records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of SafetyInspection records</returns>
        IEnumerable<SafetyInspection> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single SafetyInspection by its identifier.
        /// </summary>
        /// <param name="id">The SafetyInspection identifier</param>
        /// <returns>The SafetyInspection entity or null if not found</returns>
        SafetyInspection GetById(int id);

        /// <summary>
        /// Creates a new SafetyInspection record.
        /// </summary>
        /// <param name="entity">The SafetyInspection to create</param>
        /// <returns>The created SafetyInspection with its new ID</returns>
        SafetyInspection Create(SafetyInspection entity);

        /// <summary>
        /// Updates an existing SafetyInspection record.
        /// </summary>
        /// <param name="entity">The SafetyInspection with updated values</param>
        /// <returns>The updated SafetyInspection</returns>
        SafetyInspection Update(SafetyInspection entity);

        /// <summary>
        /// Soft-deletes a SafetyInspection record.
        /// </summary>
        /// <param name="id">The SafetyInspection identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of SafetyInspection records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches SafetyInspection records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching SafetyInspection records</returns>
        IEnumerable<SafetyInspection> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets SafetyInspection records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<SafetyInspection> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a SafetyInspection entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(SafetyInspection entity);

        /// <summary>
        /// Gets paged results for SafetyInspection.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of SafetyInspection records</returns>
        PagedResult<SafetyInspection> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports SafetyInspection records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<SafetyInspection> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a SafetyInspection with the given ID exists.
        /// </summary>
        /// <param name="id">The SafetyInspection identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for SafetyInspection records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
