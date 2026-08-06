using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Inventory;
using PowerPlantOps.Web.ViewModels.Inventory;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for SparePart business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ISparePartService : IDisposable
    {
        /// <summary>
        /// Gets all SparePart records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of SparePart records</returns>
        IEnumerable<SparePart> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single SparePart by its identifier.
        /// </summary>
        /// <param name="id">The SparePart identifier</param>
        /// <returns>The SparePart entity or null if not found</returns>
        SparePart GetById(int id);

        /// <summary>
        /// Creates a new SparePart record.
        /// </summary>
        /// <param name="entity">The SparePart to create</param>
        /// <returns>The created SparePart with its new ID</returns>
        SparePart Create(SparePart entity);

        /// <summary>
        /// Updates an existing SparePart record.
        /// </summary>
        /// <param name="entity">The SparePart with updated values</param>
        /// <returns>The updated SparePart</returns>
        SparePart Update(SparePart entity);

        /// <summary>
        /// Soft-deletes a SparePart record.
        /// </summary>
        /// <param name="id">The SparePart identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of SparePart records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches SparePart records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching SparePart records</returns>
        IEnumerable<SparePart> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets SparePart records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<SparePart> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a SparePart entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(SparePart entity);

        /// <summary>
        /// Gets paged results for SparePart.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of SparePart records</returns>
        PagedResult<SparePart> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports SparePart records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<SparePart> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a SparePart with the given ID exists.
        /// </summary>
        /// <param name="id">The SparePart identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for SparePart records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
