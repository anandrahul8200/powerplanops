using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.QualityControl;
using PowerPlantOps.Web.ViewModels.QualityControl;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for QualityTestResult business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IQualityTestResultService : IDisposable
    {
        /// <summary>
        /// Gets all QualityTestResult records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of QualityTestResult records</returns>
        IEnumerable<QualityTestResult> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single QualityTestResult by its identifier.
        /// </summary>
        /// <param name="id">The QualityTestResult identifier</param>
        /// <returns>The QualityTestResult entity or null if not found</returns>
        QualityTestResult GetById(int id);

        /// <summary>
        /// Creates a new QualityTestResult record.
        /// </summary>
        /// <param name="entity">The QualityTestResult to create</param>
        /// <returns>The created QualityTestResult with its new ID</returns>
        QualityTestResult Create(QualityTestResult entity);

        /// <summary>
        /// Updates an existing QualityTestResult record.
        /// </summary>
        /// <param name="entity">The QualityTestResult with updated values</param>
        /// <returns>The updated QualityTestResult</returns>
        QualityTestResult Update(QualityTestResult entity);

        /// <summary>
        /// Soft-deletes a QualityTestResult record.
        /// </summary>
        /// <param name="id">The QualityTestResult identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of QualityTestResult records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches QualityTestResult records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching QualityTestResult records</returns>
        IEnumerable<QualityTestResult> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets QualityTestResult records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<QualityTestResult> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a QualityTestResult entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(QualityTestResult entity);

        /// <summary>
        /// Gets paged results for QualityTestResult.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of QualityTestResult records</returns>
        PagedResult<QualityTestResult> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports QualityTestResult records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<QualityTestResult> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a QualityTestResult with the given ID exists.
        /// </summary>
        /// <param name="id">The QualityTestResult identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for QualityTestResult records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
