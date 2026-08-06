using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.QualityControl;
using PowerPlantOps.Web.ViewModels.QualityControl;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for QualityInspection business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IQualityInspectionService : IDisposable
    {
        /// <summary>
        /// Gets all QualityInspection records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of QualityInspection records</returns>
        IEnumerable<QualityInspection> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single QualityInspection by its identifier.
        /// </summary>
        /// <param name="id">The QualityInspection identifier</param>
        /// <returns>The QualityInspection entity or null if not found</returns>
        QualityInspection GetById(int id);

        /// <summary>
        /// Creates a new QualityInspection record.
        /// </summary>
        /// <param name="entity">The QualityInspection to create</param>
        /// <returns>The created QualityInspection with its new ID</returns>
        QualityInspection Create(QualityInspection entity);

        /// <summary>
        /// Updates an existing QualityInspection record.
        /// </summary>
        /// <param name="entity">The QualityInspection with updated values</param>
        /// <returns>The updated QualityInspection</returns>
        QualityInspection Update(QualityInspection entity);

        /// <summary>
        /// Soft-deletes a QualityInspection record.
        /// </summary>
        /// <param name="id">The QualityInspection identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of QualityInspection records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches QualityInspection records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching QualityInspection records</returns>
        IEnumerable<QualityInspection> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets QualityInspection records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<QualityInspection> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a QualityInspection entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(QualityInspection entity);

        /// <summary>
        /// Gets paged results for QualityInspection.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of QualityInspection records</returns>
        PagedResult<QualityInspection> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports QualityInspection records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<QualityInspection> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a QualityInspection with the given ID exists.
        /// </summary>
        /// <param name="id">The QualityInspection identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for QualityInspection records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
