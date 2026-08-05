using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Vendors;
using PowerPlantOps.Web.ViewModels.Vendors;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for VendorPerformance business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IVendorPerformanceService : IDisposable
    {
        /// <summary>
        /// Gets all VendorPerformance records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of VendorPerformance records</returns>
        IEnumerable<VendorPerformance> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single VendorPerformance by its identifier.
        /// </summary>
        /// <param name="id">The VendorPerformance identifier</param>
        /// <returns>The VendorPerformance entity or null if not found</returns>
        VendorPerformance GetById(int id);

        /// <summary>
        /// Creates a new VendorPerformance record.
        /// </summary>
        /// <param name="entity">The VendorPerformance to create</param>
        /// <returns>The created VendorPerformance with its new ID</returns>
        VendorPerformance Create(VendorPerformance entity);

        /// <summary>
        /// Updates an existing VendorPerformance record.
        /// </summary>
        /// <param name="entity">The VendorPerformance with updated values</param>
        /// <returns>The updated VendorPerformance</returns>
        VendorPerformance Update(VendorPerformance entity);

        /// <summary>
        /// Soft-deletes a VendorPerformance record.
        /// </summary>
        /// <param name="id">The VendorPerformance identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of VendorPerformance records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches VendorPerformance records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching VendorPerformance records</returns>
        IEnumerable<VendorPerformance> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets VendorPerformance records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<VendorPerformance> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a VendorPerformance entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(VendorPerformance entity);

        /// <summary>
        /// Gets paged results for VendorPerformance.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of VendorPerformance records</returns>
        PagedResult<VendorPerformance> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports VendorPerformance records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<VendorPerformance> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a VendorPerformance with the given ID exists.
        /// </summary>
        /// <param name="id">The VendorPerformance identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for VendorPerformance records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
