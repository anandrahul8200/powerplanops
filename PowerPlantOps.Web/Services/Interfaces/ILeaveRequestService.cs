using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for LeaveRequest business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface ILeaveRequestService : IDisposable
    {
        /// <summary>
        /// Gets all LeaveRequest records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of LeaveRequest records</returns>
        IEnumerable<LeaveRequest> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single LeaveRequest by its identifier.
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>The LeaveRequest entity or null if not found</returns>
        LeaveRequest GetById(int id);

        /// <summary>
        /// Creates a new LeaveRequest record.
        /// </summary>
        /// <param name="entity">The LeaveRequest to create</param>
        /// <returns>The created LeaveRequest with its new ID</returns>
        LeaveRequest Create(LeaveRequest entity);

        /// <summary>
        /// Updates an existing LeaveRequest record.
        /// </summary>
        /// <param name="entity">The LeaveRequest with updated values</param>
        /// <returns>The updated LeaveRequest</returns>
        LeaveRequest Update(LeaveRequest entity);

        /// <summary>
        /// Soft-deletes a LeaveRequest record.
        /// </summary>
        /// <param name="id">The LeaveRequest identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of LeaveRequest records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches LeaveRequest records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching LeaveRequest records</returns>
        IEnumerable<LeaveRequest> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets LeaveRequest records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<LeaveRequest> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a LeaveRequest entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(LeaveRequest entity);

        /// <summary>
        /// Gets paged results for LeaveRequest.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of LeaveRequest records</returns>
        PagedResult<LeaveRequest> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports LeaveRequest records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<LeaveRequest> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a LeaveRequest with the given ID exists.
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for LeaveRequest records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
