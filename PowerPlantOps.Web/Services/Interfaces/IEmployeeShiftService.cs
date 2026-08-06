using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for EmployeeShift business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IEmployeeShiftService : IDisposable
    {
        /// <summary>
        /// Gets all EmployeeShift records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of EmployeeShift records</returns>
        IEnumerable<EmployeeShift> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single EmployeeShift by its identifier.
        /// </summary>
        /// <param name="id">The EmployeeShift identifier</param>
        /// <returns>The EmployeeShift entity or null if not found</returns>
        EmployeeShift GetById(int id);

        /// <summary>
        /// Creates a new EmployeeShift record.
        /// </summary>
        /// <param name="entity">The EmployeeShift to create</param>
        /// <returns>The created EmployeeShift with its new ID</returns>
        EmployeeShift Create(EmployeeShift entity);

        /// <summary>
        /// Updates an existing EmployeeShift record.
        /// </summary>
        /// <param name="entity">The EmployeeShift with updated values</param>
        /// <returns>The updated EmployeeShift</returns>
        EmployeeShift Update(EmployeeShift entity);

        /// <summary>
        /// Soft-deletes a EmployeeShift record.
        /// </summary>
        /// <param name="id">The EmployeeShift identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of EmployeeShift records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches EmployeeShift records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching EmployeeShift records</returns>
        IEnumerable<EmployeeShift> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets EmployeeShift records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<EmployeeShift> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a EmployeeShift entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(EmployeeShift entity);

        /// <summary>
        /// Gets paged results for EmployeeShift.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of EmployeeShift records</returns>
        PagedResult<EmployeeShift> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports EmployeeShift records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<EmployeeShift> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a EmployeeShift with the given ID exists.
        /// </summary>
        /// <param name="id">The EmployeeShift identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for EmployeeShift records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
