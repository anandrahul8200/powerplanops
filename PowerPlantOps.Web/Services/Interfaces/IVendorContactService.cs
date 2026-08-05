using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Vendors;
using PowerPlantOps.Web.ViewModels.Vendors;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for VendorContact business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IVendorContactService : IDisposable
    {
        /// <summary>
        /// Gets all VendorContact records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of VendorContact records</returns>
        IEnumerable<VendorContact> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single VendorContact by its identifier.
        /// </summary>
        /// <param name="id">The VendorContact identifier</param>
        /// <returns>The VendorContact entity or null if not found</returns>
        VendorContact GetById(int id);

        /// <summary>
        /// Creates a new VendorContact record.
        /// </summary>
        /// <param name="entity">The VendorContact to create</param>
        /// <returns>The created VendorContact with its new ID</returns>
        VendorContact Create(VendorContact entity);

        /// <summary>
        /// Updates an existing VendorContact record.
        /// </summary>
        /// <param name="entity">The VendorContact with updated values</param>
        /// <returns>The updated VendorContact</returns>
        VendorContact Update(VendorContact entity);

        /// <summary>
        /// Soft-deletes a VendorContact record.
        /// </summary>
        /// <param name="id">The VendorContact identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of VendorContact records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches VendorContact records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching VendorContact records</returns>
        IEnumerable<VendorContact> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets VendorContact records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<VendorContact> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a VendorContact entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(VendorContact entity);

        /// <summary>
        /// Gets paged results for VendorContact.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of VendorContact records</returns>
        PagedResult<VendorContact> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports VendorContact records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<VendorContact> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a VendorContact with the given ID exists.
        /// </summary>
        /// <param name="id">The VendorContact identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for VendorContact records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
