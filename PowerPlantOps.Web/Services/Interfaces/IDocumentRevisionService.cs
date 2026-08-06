using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Documents;
using PowerPlantOps.Web.ViewModels.Documents;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for DocumentRevision business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IDocumentRevisionService : IDisposable
    {
        /// <summary>
        /// Gets all DocumentRevision records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of DocumentRevision records</returns>
        IEnumerable<DocumentRevision> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single DocumentRevision by its identifier.
        /// </summary>
        /// <param name="id">The DocumentRevision identifier</param>
        /// <returns>The DocumentRevision entity or null if not found</returns>
        DocumentRevision GetById(int id);

        /// <summary>
        /// Creates a new DocumentRevision record.
        /// </summary>
        /// <param name="entity">The DocumentRevision to create</param>
        /// <returns>The created DocumentRevision with its new ID</returns>
        DocumentRevision Create(DocumentRevision entity);

        /// <summary>
        /// Updates an existing DocumentRevision record.
        /// </summary>
        /// <param name="entity">The DocumentRevision with updated values</param>
        /// <returns>The updated DocumentRevision</returns>
        DocumentRevision Update(DocumentRevision entity);

        /// <summary>
        /// Soft-deletes a DocumentRevision record.
        /// </summary>
        /// <param name="id">The DocumentRevision identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of DocumentRevision records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches DocumentRevision records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching DocumentRevision records</returns>
        IEnumerable<DocumentRevision> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets DocumentRevision records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<DocumentRevision> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a DocumentRevision entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(DocumentRevision entity);

        /// <summary>
        /// Gets paged results for DocumentRevision.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of DocumentRevision records</returns>
        PagedResult<DocumentRevision> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports DocumentRevision records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<DocumentRevision> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a DocumentRevision with the given ID exists.
        /// </summary>
        /// <param name="id">The DocumentRevision identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for DocumentRevision records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
