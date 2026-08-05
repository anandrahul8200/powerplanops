using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.ViewModels.Inventory;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for PurchaseOrder business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IPurchaseOrderService : IDisposable
    {
        /// <summary>
        /// Gets all PurchaseOrder records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of PurchaseOrder records</returns>
        IEnumerable<PurchaseOrder> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single PurchaseOrder by its identifier.
        /// </summary>
        /// <param name="id">The PurchaseOrder identifier</param>
        /// <returns>The PurchaseOrder entity or null if not found</returns>
        PurchaseOrder GetById(int id);

        /// <summary>
        /// Creates a new PurchaseOrder record.
        /// </summary>
        /// <param name="entity">The PurchaseOrder to create</param>
        /// <returns>The created PurchaseOrder with its new ID</returns>
        PurchaseOrder Create(PurchaseOrder entity);

        /// <summary>
        /// Updates an existing PurchaseOrder record.
        /// </summary>
        /// <param name="entity">The PurchaseOrder with updated values</param>
        /// <returns>The updated PurchaseOrder</returns>
        PurchaseOrder Update(PurchaseOrder entity);

        /// <summary>
        /// Soft-deletes a PurchaseOrder record.
        /// </summary>
        /// <param name="id">The PurchaseOrder identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of PurchaseOrder records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches PurchaseOrder records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching PurchaseOrder records</returns>
        IEnumerable<PurchaseOrder> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets PurchaseOrder records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<PurchaseOrder> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a PurchaseOrder entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(PurchaseOrder entity);

        /// <summary>
        /// Gets paged results for PurchaseOrder.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of PurchaseOrder records</returns>
        PagedResult<PurchaseOrder> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports PurchaseOrder records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<PurchaseOrder> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a PurchaseOrder with the given ID exists.
        /// </summary>
        /// <param name="id">The PurchaseOrder identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for PurchaseOrder records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
