using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Training;
using PowerPlantOps.Web.ViewModels.Training;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for TrainingCourse business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ITrainingCourseService : IDisposable
    {
        /// <summary>
        /// Gets all TrainingCourse records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of TrainingCourse records</returns>
        IEnumerable<TrainingCourse> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single TrainingCourse by its identifier.
        /// </summary>
        /// <param name="id">The TrainingCourse identifier</param>
        /// <returns>The TrainingCourse entity or null if not found</returns>
        TrainingCourse GetById(int id);

        /// <summary>
        /// Creates a new TrainingCourse record.
        /// </summary>
        /// <param name="entity">The TrainingCourse to create</param>
        /// <returns>The created TrainingCourse with its new ID</returns>
        TrainingCourse Create(TrainingCourse entity);

        /// <summary>
        /// Updates an existing TrainingCourse record.
        /// </summary>
        /// <param name="entity">The TrainingCourse with updated values</param>
        /// <returns>The updated TrainingCourse</returns>
        TrainingCourse Update(TrainingCourse entity);

        /// <summary>
        /// Soft-deletes a TrainingCourse record.
        /// </summary>
        /// <param name="id">The TrainingCourse identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of TrainingCourse records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches TrainingCourse records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching TrainingCourse records</returns>
        IEnumerable<TrainingCourse> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets TrainingCourse records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<TrainingCourse> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a TrainingCourse entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(TrainingCourse entity);

        /// <summary>
        /// Gets paged results for TrainingCourse.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of TrainingCourse records</returns>
        PagedResult<TrainingCourse> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports TrainingCourse records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<TrainingCourse> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a TrainingCourse with the given ID exists.
        /// </summary>
        /// <param name="id">The TrainingCourse identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for TrainingCourse records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
