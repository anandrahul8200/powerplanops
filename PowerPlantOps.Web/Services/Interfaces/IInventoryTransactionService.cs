using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.ViewModels.Inventory;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for InventoryTransaction business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IInventoryTransactionService : IDisposable
    {
        /// <summary>
        /// Gets all InventoryTransaction records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of InventoryTransaction records</returns>
        IEnumerable<InventoryTransaction> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single InventoryTransaction by its identifier.
        /// </summary>
        /// <param name="id">The InventoryTransaction identifier</param>
        /// <returns>The InventoryTransaction entity or null if not found</returns>
        InventoryTransaction GetById(int id);

        /// <summary>
        /// Creates a new InventoryTransaction record.
        /// </summary>
        /// <param name="entity">The InventoryTransaction to create</param>
        /// <returns>The created InventoryTransaction with its new ID</returns>
        InventoryTransaction Create(InventoryTransaction entity);

        /// <summary>
        /// Updates an existing InventoryTransaction record.
        /// </summary>
        /// <param name="entity">The InventoryTransaction with updated values</param>
        /// <returns>The updated InventoryTransaction</returns>
        InventoryTransaction Update(InventoryTransaction entity);

        /// <summary>
        /// Soft-deletes a InventoryTransaction record.
        /// </summary>
        /// <param name="id">The InventoryTransaction identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of InventoryTransaction records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches InventoryTransaction records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching InventoryTransaction records</returns>
        IEnumerable<InventoryTransaction> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets InventoryTransaction records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<InventoryTransaction> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a InventoryTransaction entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(InventoryTransaction entity);

        /// <summary>
        /// Gets paged results for InventoryTransaction.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of InventoryTransaction records</returns>
        PagedResult<InventoryTransaction> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports InventoryTransaction records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<InventoryTransaction> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a InventoryTransaction with the given ID exists.
        /// </summary>
        /// <param name="id">The InventoryTransaction identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for InventoryTransaction records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
