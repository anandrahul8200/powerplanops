using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.ViewModels.Inventory;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Warehouse business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IWarehouseService : IDisposable
    {
        /// <summary>
        /// Gets all Warehouse records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Warehouse records</returns>
        IEnumerable<Warehouse> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Warehouse by its identifier.
        /// </summary>
        /// <param name="id">The Warehouse identifier</param>
        /// <returns>The Warehouse entity or null if not found</returns>
        Warehouse GetById(int id);

        /// <summary>
        /// Creates a new Warehouse record.
        /// </summary>
        /// <param name="entity">The Warehouse to create</param>
        /// <returns>The created Warehouse with its new ID</returns>
        Warehouse Create(Warehouse entity);

        /// <summary>
        /// Updates an existing Warehouse record.
        /// </summary>
        /// <param name="entity">The Warehouse with updated values</param>
        /// <returns>The updated Warehouse</returns>
        Warehouse Update(Warehouse entity);

        /// <summary>
        /// Soft-deletes a Warehouse record.
        /// </summary>
        /// <param name="id">The Warehouse identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Warehouse records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Warehouse records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Warehouse records</returns>
        IEnumerable<Warehouse> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Warehouse records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Warehouse> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Warehouse entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Warehouse entity);

        /// <summary>
        /// Gets paged results for Warehouse.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Warehouse records</returns>
        PagedResult<Warehouse> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Warehouse records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Warehouse> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Warehouse with the given ID exists.
        /// </summary>
        /// <param name="id">The Warehouse identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Warehouse records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
