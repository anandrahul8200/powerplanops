using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Compliance;
using PowerPlantOps.Web.ViewModels.Compliance;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for ComplianceDocument business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IComplianceDocumentService : IDisposable
    {
        /// <summary>
        /// Gets all ComplianceDocument records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of ComplianceDocument records</returns>
        IEnumerable<ComplianceDocument> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single ComplianceDocument by its identifier.
        /// </summary>
        /// <param name="id">The ComplianceDocument identifier</param>
        /// <returns>The ComplianceDocument entity or null if not found</returns>
        ComplianceDocument GetById(int id);

        /// <summary>
        /// Creates a new ComplianceDocument record.
        /// </summary>
        /// <param name="entity">The ComplianceDocument to create</param>
        /// <returns>The created ComplianceDocument with its new ID</returns>
        ComplianceDocument Create(ComplianceDocument entity);

        /// <summary>
        /// Updates an existing ComplianceDocument record.
        /// </summary>
        /// <param name="entity">The ComplianceDocument with updated values</param>
        /// <returns>The updated ComplianceDocument</returns>
        ComplianceDocument Update(ComplianceDocument entity);

        /// <summary>
        /// Soft-deletes a ComplianceDocument record.
        /// </summary>
        /// <param name="id">The ComplianceDocument identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of ComplianceDocument records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches ComplianceDocument records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching ComplianceDocument records</returns>
        IEnumerable<ComplianceDocument> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets ComplianceDocument records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<ComplianceDocument> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a ComplianceDocument entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(ComplianceDocument entity);

        /// <summary>
        /// Gets paged results for ComplianceDocument.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of ComplianceDocument records</returns>
        PagedResult<ComplianceDocument> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports ComplianceDocument records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<ComplianceDocument> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a ComplianceDocument with the given ID exists.
        /// </summary>
        /// <param name="id">The ComplianceDocument identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for ComplianceDocument records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
