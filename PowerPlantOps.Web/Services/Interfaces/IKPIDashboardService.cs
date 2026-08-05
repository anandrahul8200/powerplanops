using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Analytics;
using PowerPlantOps.Web.ViewModels.Analytics;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for KPIDashboard business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IKPIDashboardService : IDisposable
    {
        /// <summary>
        /// Gets all KPIDashboard records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of KPIDashboard records</returns>
        IEnumerable<KPIDashboard> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single KPIDashboard by its identifier.
        /// </summary>
        /// <param name="id">The KPIDashboard identifier</param>
        /// <returns>The KPIDashboard entity or null if not found</returns>
        KPIDashboard GetById(int id);

        /// <summary>
        /// Creates a new KPIDashboard record.
        /// </summary>
        /// <param name="entity">The KPIDashboard to create</param>
        /// <returns>The created KPIDashboard with its new ID</returns>
        KPIDashboard Create(KPIDashboard entity);

        /// <summary>
        /// Updates an existing KPIDashboard record.
        /// </summary>
        /// <param name="entity">The KPIDashboard with updated values</param>
        /// <returns>The updated KPIDashboard</returns>
        KPIDashboard Update(KPIDashboard entity);

        /// <summary>
        /// Soft-deletes a KPIDashboard record.
        /// </summary>
        /// <param name="id">The KPIDashboard identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of KPIDashboard records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches KPIDashboard records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching KPIDashboard records</returns>
        IEnumerable<KPIDashboard> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets KPIDashboard records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<KPIDashboard> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a KPIDashboard entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(KPIDashboard entity);

        /// <summary>
        /// Gets paged results for KPIDashboard.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of KPIDashboard records</returns>
        PagedResult<KPIDashboard> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports KPIDashboard records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<KPIDashboard> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a KPIDashboard with the given ID exists.
        /// </summary>
        /// <param name="id">The KPIDashboard identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for KPIDashboard records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
