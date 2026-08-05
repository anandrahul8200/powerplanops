using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Communications;
using PowerPlantOps.Web.ViewModels.Communications;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Announcement business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IAnnouncementService : IDisposable
    {
        /// <summary>
        /// Gets all Announcement records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Announcement records</returns>
        IEnumerable<Announcement> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Announcement by its identifier.
        /// </summary>
        /// <param name="id">The Announcement identifier</param>
        /// <returns>The Announcement entity or null if not found</returns>
        Announcement GetById(int id);

        /// <summary>
        /// Creates a new Announcement record.
        /// </summary>
        /// <param name="entity">The Announcement to create</param>
        /// <returns>The created Announcement with its new ID</returns>
        Announcement Create(Announcement entity);

        /// <summary>
        /// Updates an existing Announcement record.
        /// </summary>
        /// <param name="entity">The Announcement with updated values</param>
        /// <returns>The updated Announcement</returns>
        Announcement Update(Announcement entity);

        /// <summary>
        /// Soft-deletes a Announcement record.
        /// </summary>
        /// <param name="id">The Announcement identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Announcement records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Announcement records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Announcement records</returns>
        IEnumerable<Announcement> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Announcement records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Announcement> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Announcement entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Announcement entity);

        /// <summary>
        /// Gets paged results for Announcement.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Announcement records</returns>
        PagedResult<Announcement> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Announcement records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Announcement> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Announcement with the given ID exists.
        /// </summary>
        /// <param name="id">The Announcement identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Announcement records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
