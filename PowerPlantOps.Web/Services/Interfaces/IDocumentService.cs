using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Documents;
using PowerPlantOps.Web.ViewModels.Documents;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Document business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IDocumentService : IDisposable
    {
        /// <summary>
        /// Gets all Document records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Document records</returns>
        IEnumerable<Document> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Document by its identifier.
        /// </summary>
        /// <param name="id">The Document identifier</param>
        /// <returns>The Document entity or null if not found</returns>
        Document GetById(int id);

        /// <summary>
        /// Creates a new Document record.
        /// </summary>
        /// <param name="entity">The Document to create</param>
        /// <returns>The created Document with its new ID</returns>
        Document Create(Document entity);

        /// <summary>
        /// Updates an existing Document record.
        /// </summary>
        /// <param name="entity">The Document with updated values</param>
        /// <returns>The updated Document</returns>
        Document Update(Document entity);

        /// <summary>
        /// Soft-deletes a Document record.
        /// </summary>
        /// <param name="id">The Document identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Document records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Document records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Document records</returns>
        IEnumerable<Document> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Document records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Document> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Document entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Document entity);

        /// <summary>
        /// Gets paged results for Document.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Document records</returns>
        PagedResult<Document> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Document records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Document> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Document with the given ID exists.
        /// </summary>
        /// <param name="id">The Document identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Document records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
