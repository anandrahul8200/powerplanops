using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Training;
using PowerPlantOps.Web.ViewModels.Training;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for TrainingRecord business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ITrainingRecordService : IDisposable
    {
        /// <summary>
        /// Gets all TrainingRecord records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of TrainingRecord records</returns>
        IEnumerable<TrainingRecord> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single TrainingRecord by its identifier.
        /// </summary>
        /// <param name="id">The TrainingRecord identifier</param>
        /// <returns>The TrainingRecord entity or null if not found</returns>
        TrainingRecord GetById(int id);

        /// <summary>
        /// Creates a new TrainingRecord record.
        /// </summary>
        /// <param name="entity">The TrainingRecord to create</param>
        /// <returns>The created TrainingRecord with its new ID</returns>
        TrainingRecord Create(TrainingRecord entity);

        /// <summary>
        /// Updates an existing TrainingRecord record.
        /// </summary>
        /// <param name="entity">The TrainingRecord with updated values</param>
        /// <returns>The updated TrainingRecord</returns>
        TrainingRecord Update(TrainingRecord entity);

        /// <summary>
        /// Soft-deletes a TrainingRecord record.
        /// </summary>
        /// <param name="id">The TrainingRecord identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of TrainingRecord records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches TrainingRecord records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching TrainingRecord records</returns>
        IEnumerable<TrainingRecord> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets TrainingRecord records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<TrainingRecord> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a TrainingRecord entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(TrainingRecord entity);

        /// <summary>
        /// Gets paged results for TrainingRecord.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of TrainingRecord records</returns>
        PagedResult<TrainingRecord> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports TrainingRecord records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<TrainingRecord> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a TrainingRecord with the given ID exists.
        /// </summary>
        /// <param name="id">The TrainingRecord identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for TrainingRecord records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
