using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Employee business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IEmployeeService : IDisposable
    {
        /// <summary>
        /// Gets all Employee records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Employee records</returns>
        IEnumerable<Employee> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Employee by its identifier.
        /// </summary>
        /// <param name="id">The Employee identifier</param>
        /// <returns>The Employee entity or null if not found</returns>
        Employee GetById(int id);

        /// <summary>
        /// Creates a new Employee record.
        /// </summary>
        /// <param name="entity">The Employee to create</param>
        /// <returns>The created Employee with its new ID</returns>
        Employee Create(Employee entity);

        /// <summary>
        /// Updates an existing Employee record.
        /// </summary>
        /// <param name="entity">The Employee with updated values</param>
        /// <returns>The updated Employee</returns>
        Employee Update(Employee entity);

        /// <summary>
        /// Soft-deletes a Employee record.
        /// </summary>
        /// <param name="id">The Employee identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Employee records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Employee records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Employee records</returns>
        IEnumerable<Employee> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Employee records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Employee> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Employee entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Employee entity);

        /// <summary>
        /// Gets paged results for Employee.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Employee records</returns>
        PagedResult<Employee> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Employee records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Employee> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Employee with the given ID exists.
        /// </summary>
        /// <param name="id">The Employee identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Employee records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
