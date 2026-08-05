using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Financial;
using PowerPlantOps.Web.ViewModels.Financial;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Budget business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IBudgetService : IDisposable
    {
        /// <summary>
        /// Gets all Budget records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Budget records</returns>
        IEnumerable<Budget> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Budget by its identifier.
        /// </summary>
        /// <param name="id">The Budget identifier</param>
        /// <returns>The Budget entity or null if not found</returns>
        Budget GetById(int id);

        /// <summary>
        /// Creates a new Budget record.
        /// </summary>
        /// <param name="entity">The Budget to create</param>
        /// <returns>The created Budget with its new ID</returns>
        Budget Create(Budget entity);

        /// <summary>
        /// Updates an existing Budget record.
        /// </summary>
        /// <param name="entity">The Budget with updated values</param>
        /// <returns>The updated Budget</returns>
        Budget Update(Budget entity);

        /// <summary>
        /// Soft-deletes a Budget record.
        /// </summary>
        /// <param name="id">The Budget identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Budget records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Budget records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Budget records</returns>
        IEnumerable<Budget> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Budget records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Budget> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Budget entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Budget entity);

        /// <summary>
        /// Gets paged results for Budget.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Budget records</returns>
        PagedResult<Budget> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Budget records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Budget> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Budget with the given ID exists.
        /// </summary>
        /// <param name="id">The Budget identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Budget records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
