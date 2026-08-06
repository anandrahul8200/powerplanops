using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Training;
using PowerPlantOps.Web.ViewModels.Training;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for TrainingSession business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ITrainingSessionService : IDisposable
    {
        /// <summary>
        /// Gets all TrainingSession records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of TrainingSession records</returns>
        IEnumerable<TrainingSession> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single TrainingSession by its identifier.
        /// </summary>
        /// <param name="id">The TrainingSession identifier</param>
        /// <returns>The TrainingSession entity or null if not found</returns>
        TrainingSession GetById(int id);

        /// <summary>
        /// Creates a new TrainingSession record.
        /// </summary>
        /// <param name="entity">The TrainingSession to create</param>
        /// <returns>The created TrainingSession with its new ID</returns>
        TrainingSession Create(TrainingSession entity);

        /// <summary>
        /// Updates an existing TrainingSession record.
        /// </summary>
        /// <param name="entity">The TrainingSession with updated values</param>
        /// <returns>The updated TrainingSession</returns>
        TrainingSession Update(TrainingSession entity);

        /// <summary>
        /// Soft-deletes a TrainingSession record.
        /// </summary>
        /// <param name="id">The TrainingSession identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of TrainingSession records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches TrainingSession records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching TrainingSession records</returns>
        IEnumerable<TrainingSession> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets TrainingSession records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<TrainingSession> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a TrainingSession entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(TrainingSession entity);

        /// <summary>
        /// Gets paged results for TrainingSession.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of TrainingSession records</returns>
        PagedResult<TrainingSession> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports TrainingSession records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<TrainingSession> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a TrainingSession with the given ID exists.
        /// </summary>
        /// <param name="id">The TrainingSession identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for TrainingSession records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
