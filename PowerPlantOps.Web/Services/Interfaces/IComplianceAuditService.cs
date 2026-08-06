using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Compliance;
using PowerPlantOps.Web.ViewModels.Compliance;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for ComplianceAudit business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IComplianceAuditService : IDisposable
    {
        /// <summary>
        /// Gets all ComplianceAudit records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of ComplianceAudit records</returns>
        IEnumerable<ComplianceAudit> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single ComplianceAudit by its identifier.
        /// </summary>
        /// <param name="id">The ComplianceAudit identifier</param>
        /// <returns>The ComplianceAudit entity or null if not found</returns>
        ComplianceAudit GetById(int id);

        /// <summary>
        /// Creates a new ComplianceAudit record.
        /// </summary>
        /// <param name="entity">The ComplianceAudit to create</param>
        /// <returns>The created ComplianceAudit with its new ID</returns>
        ComplianceAudit Create(ComplianceAudit entity);

        /// <summary>
        /// Updates an existing ComplianceAudit record.
        /// </summary>
        /// <param name="entity">The ComplianceAudit with updated values</param>
        /// <returns>The updated ComplianceAudit</returns>
        ComplianceAudit Update(ComplianceAudit entity);

        /// <summary>
        /// Soft-deletes a ComplianceAudit record.
        /// </summary>
        /// <param name="id">The ComplianceAudit identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of ComplianceAudit records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches ComplianceAudit records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching ComplianceAudit records</returns>
        IEnumerable<ComplianceAudit> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets ComplianceAudit records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<ComplianceAudit> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a ComplianceAudit entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(ComplianceAudit entity);

        /// <summary>
        /// Gets paged results for ComplianceAudit.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of ComplianceAudit records</returns>
        PagedResult<ComplianceAudit> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports ComplianceAudit records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<ComplianceAudit> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a ComplianceAudit with the given ID exists.
        /// </summary>
        /// <param name="id">The ComplianceAudit identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for ComplianceAudit records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
