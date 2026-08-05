using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Department business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IDepartmentService : IDisposable
    {
        /// <summary>
        /// Gets all Department records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Department records</returns>
        IEnumerable<Department> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Department by its identifier.
        /// </summary>
        /// <param name="id">The Department identifier</param>
        /// <returns>The Department entity or null if not found</returns>
        Department GetById(int id);

        /// <summary>
        /// Creates a new Department record.
        /// </summary>
        /// <param name="entity">The Department to create</param>
        /// <returns>The created Department with its new ID</returns>
        Department Create(Department entity);

        /// <summary>
        /// Updates an existing Department record.
        /// </summary>
        /// <param name="entity">The Department with updated values</param>
        /// <returns>The updated Department</returns>
        Department Update(Department entity);

        /// <summary>
        /// Soft-deletes a Department record.
        /// </summary>
        /// <param name="id">The Department identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Department records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Department records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Department records</returns>
        IEnumerable<Department> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Department records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Department> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Department entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Department entity);

        /// <summary>
        /// Gets paged results for Department.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Department records</returns>
        PagedResult<Department> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Department records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Department> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Department with the given ID exists.
        /// </summary>
        /// <param name="id">The Department identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Department records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
