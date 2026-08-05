using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Financial;
using PowerPlantOps.Web.ViewModels.Financial;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Invoice business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IInvoiceService : IDisposable
    {
        /// <summary>
        /// Gets all Invoice records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Invoice records</returns>
        IEnumerable<Invoice> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Invoice by its identifier.
        /// </summary>
        /// <param name="id">The Invoice identifier</param>
        /// <returns>The Invoice entity or null if not found</returns>
        Invoice GetById(int id);

        /// <summary>
        /// Creates a new Invoice record.
        /// </summary>
        /// <param name="entity">The Invoice to create</param>
        /// <returns>The created Invoice with its new ID</returns>
        Invoice Create(Invoice entity);

        /// <summary>
        /// Updates an existing Invoice record.
        /// </summary>
        /// <param name="entity">The Invoice with updated values</param>
        /// <returns>The updated Invoice</returns>
        Invoice Update(Invoice entity);

        /// <summary>
        /// Soft-deletes a Invoice record.
        /// </summary>
        /// <param name="id">The Invoice identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Invoice records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Invoice records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Invoice records</returns>
        IEnumerable<Invoice> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Invoice records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Invoice> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Invoice entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Invoice entity);

        /// <summary>
        /// Gets paged results for Invoice.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Invoice records</returns>
        PagedResult<Invoice> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Invoice records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Invoice> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Invoice with the given ID exists.
        /// </summary>
        /// <param name="id">The Invoice identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Invoice records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
