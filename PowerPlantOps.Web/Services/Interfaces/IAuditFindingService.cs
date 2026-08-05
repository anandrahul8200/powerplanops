using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Compliance;
using PowerPlantOps.Web.ViewModels.Compliance;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for AuditFinding business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IAuditFindingService : IDisposable
    {
        /// <summary>
        /// Gets all AuditFinding records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of AuditFinding records</returns>
        IEnumerable<AuditFinding> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single AuditFinding by its identifier.
        /// </summary>
        /// <param name="id">The AuditFinding identifier</param>
        /// <returns>The AuditFinding entity or null if not found</returns>
        AuditFinding GetById(int id);

        /// <summary>
        /// Creates a new AuditFinding record.
        /// </summary>
        /// <param name="entity">The AuditFinding to create</param>
        /// <returns>The created AuditFinding with its new ID</returns>
        AuditFinding Create(AuditFinding entity);

        /// <summary>
        /// Updates an existing AuditFinding record.
        /// </summary>
        /// <param name="entity">The AuditFinding with updated values</param>
        /// <returns>The updated AuditFinding</returns>
        AuditFinding Update(AuditFinding entity);

        /// <summary>
        /// Soft-deletes a AuditFinding record.
        /// </summary>
        /// <param name="id">The AuditFinding identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of AuditFinding records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches AuditFinding records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching AuditFinding records</returns>
        IEnumerable<AuditFinding> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets AuditFinding records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<AuditFinding> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a AuditFinding entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(AuditFinding entity);

        /// <summary>
        /// Gets paged results for AuditFinding.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of AuditFinding records</returns>
        PagedResult<AuditFinding> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports AuditFinding records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<AuditFinding> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a AuditFinding with the given ID exists.
        /// </summary>
        /// <param name="id">The AuditFinding identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for AuditFinding records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
