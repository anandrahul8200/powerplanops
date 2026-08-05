using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Assets;
using PowerPlantOps.Web.ViewModels.Assets;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for AssetMaintenanceHistory business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IAssetMaintenanceHistoryService : IDisposable
    {
        /// <summary>
        /// Gets all AssetMaintenanceHistory records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of AssetMaintenanceHistory records</returns>
        IEnumerable<AssetMaintenanceHistory> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single AssetMaintenanceHistory by its identifier.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <returns>The AssetMaintenanceHistory entity or null if not found</returns>
        AssetMaintenanceHistory GetById(int id);

        /// <summary>
        /// Creates a new AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="entity">The AssetMaintenanceHistory to create</param>
        /// <returns>The created AssetMaintenanceHistory with its new ID</returns>
        AssetMaintenanceHistory Create(AssetMaintenanceHistory entity);

        /// <summary>
        /// Updates an existing AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="entity">The AssetMaintenanceHistory with updated values</param>
        /// <returns>The updated AssetMaintenanceHistory</returns>
        AssetMaintenanceHistory Update(AssetMaintenanceHistory entity);

        /// <summary>
        /// Soft-deletes a AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of AssetMaintenanceHistory records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches AssetMaintenanceHistory records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching AssetMaintenanceHistory records</returns>
        IEnumerable<AssetMaintenanceHistory> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets AssetMaintenanceHistory records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<AssetMaintenanceHistory> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a AssetMaintenanceHistory entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(AssetMaintenanceHistory entity);

        /// <summary>
        /// Gets paged results for AssetMaintenanceHistory.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of AssetMaintenanceHistory records</returns>
        PagedResult<AssetMaintenanceHistory> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports AssetMaintenanceHistory records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<AssetMaintenanceHistory> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a AssetMaintenanceHistory with the given ID exists.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for AssetMaintenanceHistory records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
