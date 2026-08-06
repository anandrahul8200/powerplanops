using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Scheduling;
using PowerPlantOps.Web.ViewModels.Scheduling;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for PlantSchedule business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IPlantScheduleService : IDisposable
    {
        /// <summary>
        /// Gets all PlantSchedule records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of PlantSchedule records</returns>
        IEnumerable<PlantSchedule> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single PlantSchedule by its identifier.
        /// </summary>
        /// <param name="id">The PlantSchedule identifier</param>
        /// <returns>The PlantSchedule entity or null if not found</returns>
        PlantSchedule GetById(int id);

        /// <summary>
        /// Creates a new PlantSchedule record.
        /// </summary>
        /// <param name="entity">The PlantSchedule to create</param>
        /// <returns>The created PlantSchedule with its new ID</returns>
        PlantSchedule Create(PlantSchedule entity);

        /// <summary>
        /// Updates an existing PlantSchedule record.
        /// </summary>
        /// <param name="entity">The PlantSchedule with updated values</param>
        /// <returns>The updated PlantSchedule</returns>
        PlantSchedule Update(PlantSchedule entity);

        /// <summary>
        /// Soft-deletes a PlantSchedule record.
        /// </summary>
        /// <param name="id">The PlantSchedule identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of PlantSchedule records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches PlantSchedule records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching PlantSchedule records</returns>
        IEnumerable<PlantSchedule> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets PlantSchedule records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<PlantSchedule> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a PlantSchedule entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(PlantSchedule entity);

        /// <summary>
        /// Gets paged results for PlantSchedule.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of PlantSchedule records</returns>
        PagedResult<PlantSchedule> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports PlantSchedule records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<PlantSchedule> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a PlantSchedule with the given ID exists.
        /// </summary>
        /// <param name="id">The PlantSchedule identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for PlantSchedule records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
