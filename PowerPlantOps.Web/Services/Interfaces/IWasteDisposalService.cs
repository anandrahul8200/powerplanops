using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.ViewModels.Environmental;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for WasteDisposal business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IWasteDisposalService : IDisposable
    {
        /// <summary>
        /// Gets all WasteDisposal records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of WasteDisposal records</returns>
        IEnumerable<WasteDisposal> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single WasteDisposal by its identifier.
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
        /// <returns>The WasteDisposal entity or null if not found</returns>
        WasteDisposal GetById(int id);

        /// <summary>
        /// Creates a new WasteDisposal record.
        /// </summary>
        /// <param name="entity">The WasteDisposal to create</param>
        /// <returns>The created WasteDisposal with its new ID</returns>
        WasteDisposal Create(WasteDisposal entity);

        /// <summary>
        /// Updates an existing WasteDisposal record.
        /// </summary>
        /// <param name="entity">The WasteDisposal with updated values</param>
        /// <returns>The updated WasteDisposal</returns>
        WasteDisposal Update(WasteDisposal entity);

        /// <summary>
        /// Soft-deletes a WasteDisposal record.
        /// </summary>
        /// <param name="id">The WasteDisposal identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of WasteDisposal records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches WasteDisposal records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching WasteDisposal records</returns>
        IEnumerable<WasteDisposal> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets WasteDisposal records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<WasteDisposal> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a WasteDisposal entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(WasteDisposal entity);

        /// <summary>
        /// Gets paged results for WasteDisposal.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of WasteDisposal records</returns>
        PagedResult<WasteDisposal> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports WasteDisposal records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<WasteDisposal> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a WasteDisposal with the given ID exists.
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for WasteDisposal records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
