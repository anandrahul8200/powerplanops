using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.ViewModels.Inventory;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for StockAdjustment business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IStockAdjustmentService : IDisposable
    {
        /// <summary>
        /// Gets all StockAdjustment records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of StockAdjustment records</returns>
        IEnumerable<StockAdjustment> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single StockAdjustment by its identifier.
        /// </summary>
        /// <param name="id">The StockAdjustment identifier</param>
        /// <returns>The StockAdjustment entity or null if not found</returns>
        StockAdjustment GetById(int id);

        /// <summary>
        /// Creates a new StockAdjustment record.
        /// </summary>
        /// <param name="entity">The StockAdjustment to create</param>
        /// <returns>The created StockAdjustment with its new ID</returns>
        StockAdjustment Create(StockAdjustment entity);

        /// <summary>
        /// Updates an existing StockAdjustment record.
        /// </summary>
        /// <param name="entity">The StockAdjustment with updated values</param>
        /// <returns>The updated StockAdjustment</returns>
        StockAdjustment Update(StockAdjustment entity);

        /// <summary>
        /// Soft-deletes a StockAdjustment record.
        /// </summary>
        /// <param name="id">The StockAdjustment identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of StockAdjustment records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches StockAdjustment records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching StockAdjustment records</returns>
        IEnumerable<StockAdjustment> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets StockAdjustment records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<StockAdjustment> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a StockAdjustment entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(StockAdjustment entity);

        /// <summary>
        /// Gets paged results for StockAdjustment.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of StockAdjustment records</returns>
        PagedResult<StockAdjustment> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports StockAdjustment records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<StockAdjustment> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a StockAdjustment with the given ID exists.
        /// </summary>
        /// <param name="id">The StockAdjustment identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for StockAdjustment records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
