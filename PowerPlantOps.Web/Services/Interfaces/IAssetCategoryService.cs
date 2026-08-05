using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Assets;
using PowerPlantOps.Web.ViewModels.Assets;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for AssetCategory business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IAssetCategoryService : IDisposable
    {
        /// <summary>
        /// Gets all AssetCategory records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of AssetCategory records</returns>
        IEnumerable<AssetCategory> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single AssetCategory by its identifier.
        /// </summary>
        /// <param name="id">The AssetCategory identifier</param>
        /// <returns>The AssetCategory entity or null if not found</returns>
        AssetCategory GetById(int id);

        /// <summary>
        /// Creates a new AssetCategory record.
        /// </summary>
        /// <param name="entity">The AssetCategory to create</param>
        /// <returns>The created AssetCategory with its new ID</returns>
        AssetCategory Create(AssetCategory entity);

        /// <summary>
        /// Updates an existing AssetCategory record.
        /// </summary>
        /// <param name="entity">The AssetCategory with updated values</param>
        /// <returns>The updated AssetCategory</returns>
        AssetCategory Update(AssetCategory entity);

        /// <summary>
        /// Soft-deletes a AssetCategory record.
        /// </summary>
        /// <param name="id">The AssetCategory identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of AssetCategory records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches AssetCategory records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching AssetCategory records</returns>
        IEnumerable<AssetCategory> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets AssetCategory records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<AssetCategory> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a AssetCategory entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(AssetCategory entity);

        /// <summary>
        /// Gets paged results for AssetCategory.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of AssetCategory records</returns>
        PagedResult<AssetCategory> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports AssetCategory records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<AssetCategory> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a AssetCategory with the given ID exists.
        /// </summary>
        /// <param name="id">The AssetCategory identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for AssetCategory records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
