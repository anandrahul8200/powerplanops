using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for EmployeeCertification business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IEmployeeCertificationService : IDisposable
    {
        /// <summary>
        /// Gets all EmployeeCertification records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of EmployeeCertification records</returns>
        IEnumerable<EmployeeCertification> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single EmployeeCertification by its identifier.
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
        /// <returns>The EmployeeCertification entity or null if not found</returns>
        EmployeeCertification GetById(int id);

        /// <summary>
        /// Creates a new EmployeeCertification record.
        /// </summary>
        /// <param name="entity">The EmployeeCertification to create</param>
        /// <returns>The created EmployeeCertification with its new ID</returns>
        EmployeeCertification Create(EmployeeCertification entity);

        /// <summary>
        /// Updates an existing EmployeeCertification record.
        /// </summary>
        /// <param name="entity">The EmployeeCertification with updated values</param>
        /// <returns>The updated EmployeeCertification</returns>
        EmployeeCertification Update(EmployeeCertification entity);

        /// <summary>
        /// Soft-deletes a EmployeeCertification record.
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of EmployeeCertification records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches EmployeeCertification records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching EmployeeCertification records</returns>
        IEnumerable<EmployeeCertification> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets EmployeeCertification records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<EmployeeCertification> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a EmployeeCertification entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(EmployeeCertification entity);

        /// <summary>
        /// Gets paged results for EmployeeCertification.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of EmployeeCertification records</returns>
        PagedResult<EmployeeCertification> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports EmployeeCertification records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<EmployeeCertification> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a EmployeeCertification with the given ID exists.
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for EmployeeCertification records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
