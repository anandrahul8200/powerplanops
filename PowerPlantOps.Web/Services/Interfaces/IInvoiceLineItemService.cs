using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Financial;
using PowerPlantOps.Web.ViewModels.Financial;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for InvoiceLineItem business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IInvoiceLineItemService : IDisposable
    {
        /// <summary>
        /// Gets all InvoiceLineItem records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of InvoiceLineItem records</returns>
        IEnumerable<InvoiceLineItem> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single InvoiceLineItem by its identifier.
        /// </summary>
        /// <param name="id">The InvoiceLineItem identifier</param>
        /// <returns>The InvoiceLineItem entity or null if not found</returns>
        InvoiceLineItem GetById(int id);

        /// <summary>
        /// Creates a new InvoiceLineItem record.
        /// </summary>
        /// <param name="entity">The InvoiceLineItem to create</param>
        /// <returns>The created InvoiceLineItem with its new ID</returns>
        InvoiceLineItem Create(InvoiceLineItem entity);

        /// <summary>
        /// Updates an existing InvoiceLineItem record.
        /// </summary>
        /// <param name="entity">The InvoiceLineItem with updated values</param>
        /// <returns>The updated InvoiceLineItem</returns>
        InvoiceLineItem Update(InvoiceLineItem entity);

        /// <summary>
        /// Soft-deletes a InvoiceLineItem record.
        /// </summary>
        /// <param name="id">The InvoiceLineItem identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of InvoiceLineItem records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches InvoiceLineItem records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching InvoiceLineItem records</returns>
        IEnumerable<InvoiceLineItem> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets InvoiceLineItem records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<InvoiceLineItem> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a InvoiceLineItem entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(InvoiceLineItem entity);

        /// <summary>
        /// Gets paged results for InvoiceLineItem.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of InvoiceLineItem records</returns>
        PagedResult<InvoiceLineItem> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports InvoiceLineItem records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<InvoiceLineItem> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a InvoiceLineItem with the given ID exists.
        /// </summary>
        /// <param name="id">The InvoiceLineItem identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for InvoiceLineItem records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
