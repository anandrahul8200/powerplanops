using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Financial;
using PowerPlantOps.Web.ViewModels.Financial;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for BudgetLineItem business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IBudgetLineItemService : IDisposable
    {
        /// <summary>
        /// Gets all BudgetLineItem records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of BudgetLineItem records</returns>
        IEnumerable<BudgetLineItem> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single BudgetLineItem by its identifier.
        /// </summary>
        /// <param name="id">The BudgetLineItem identifier</param>
        /// <returns>The BudgetLineItem entity or null if not found</returns>
        BudgetLineItem GetById(int id);

        /// <summary>
        /// Creates a new BudgetLineItem record.
        /// </summary>
        /// <param name="entity">The BudgetLineItem to create</param>
        /// <returns>The created BudgetLineItem with its new ID</returns>
        BudgetLineItem Create(BudgetLineItem entity);

        /// <summary>
        /// Updates an existing BudgetLineItem record.
        /// </summary>
        /// <param name="entity">The BudgetLineItem with updated values</param>
        /// <returns>The updated BudgetLineItem</returns>
        BudgetLineItem Update(BudgetLineItem entity);

        /// <summary>
        /// Soft-deletes a BudgetLineItem record.
        /// </summary>
        /// <param name="id">The BudgetLineItem identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of BudgetLineItem records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches BudgetLineItem records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching BudgetLineItem records</returns>
        IEnumerable<BudgetLineItem> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets BudgetLineItem records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<BudgetLineItem> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a BudgetLineItem entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(BudgetLineItem entity);

        /// <summary>
        /// Gets paged results for BudgetLineItem.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of BudgetLineItem records</returns>
        PagedResult<BudgetLineItem> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports BudgetLineItem records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<BudgetLineItem> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a BudgetLineItem with the given ID exists.
        /// </summary>
        /// <param name="id">The BudgetLineItem identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for BudgetLineItem records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
