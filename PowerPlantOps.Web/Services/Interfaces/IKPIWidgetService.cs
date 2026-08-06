using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Analytics;
using PowerPlantOps.Web.ViewModels.Analytics;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for KPIWidget business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IKPIWidgetService : IDisposable
    {
        /// <summary>
        /// Gets all KPIWidget records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of KPIWidget records</returns>
        IEnumerable<KPIWidget> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single KPIWidget by its identifier.
        /// </summary>
        /// <param name="id">The KPIWidget identifier</param>
        /// <returns>The KPIWidget entity or null if not found</returns>
        KPIWidget GetById(int id);

        /// <summary>
        /// Creates a new KPIWidget record.
        /// </summary>
        /// <param name="entity">The KPIWidget to create</param>
        /// <returns>The created KPIWidget with its new ID</returns>
        KPIWidget Create(KPIWidget entity);

        /// <summary>
        /// Updates an existing KPIWidget record.
        /// </summary>
        /// <param name="entity">The KPIWidget with updated values</param>
        /// <returns>The updated KPIWidget</returns>
        KPIWidget Update(KPIWidget entity);

        /// <summary>
        /// Soft-deletes a KPIWidget record.
        /// </summary>
        /// <param name="id">The KPIWidget identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of KPIWidget records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches KPIWidget records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching KPIWidget records</returns>
        IEnumerable<KPIWidget> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets KPIWidget records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<KPIWidget> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a KPIWidget entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(KPIWidget entity);

        /// <summary>
        /// Gets paged results for KPIWidget.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of KPIWidget records</returns>
        PagedResult<KPIWidget> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports KPIWidget records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<KPIWidget> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a KPIWidget with the given ID exists.
        /// </summary>
        /// <param name="id">The KPIWidget identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for KPIWidget records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
