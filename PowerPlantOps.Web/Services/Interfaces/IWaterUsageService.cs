using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.ViewModels.Environmental;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for WaterUsage business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IWaterUsageService : IDisposable
    {
        /// <summary>
        /// Gets all WaterUsage records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of WaterUsage records</returns>
        IEnumerable<WaterUsage> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single WaterUsage by its identifier.
        /// </summary>
        /// <param name="id">The WaterUsage identifier</param>
        /// <returns>The WaterUsage entity or null if not found</returns>
        WaterUsage GetById(int id);

        /// <summary>
        /// Creates a new WaterUsage record.
        /// </summary>
        /// <param name="entity">The WaterUsage to create</param>
        /// <returns>The created WaterUsage with its new ID</returns>
        WaterUsage Create(WaterUsage entity);

        /// <summary>
        /// Updates an existing WaterUsage record.
        /// </summary>
        /// <param name="entity">The WaterUsage with updated values</param>
        /// <returns>The updated WaterUsage</returns>
        WaterUsage Update(WaterUsage entity);

        /// <summary>
        /// Soft-deletes a WaterUsage record.
        /// </summary>
        /// <param name="id">The WaterUsage identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of WaterUsage records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches WaterUsage records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching WaterUsage records</returns>
        IEnumerable<WaterUsage> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets WaterUsage records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<WaterUsage> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a WaterUsage entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(WaterUsage entity);

        /// <summary>
        /// Gets paged results for WaterUsage.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of WaterUsage records</returns>
        PagedResult<WaterUsage> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports WaterUsage records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<WaterUsage> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a WaterUsage with the given ID exists.
        /// </summary>
        /// <param name="id">The WaterUsage identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for WaterUsage records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
