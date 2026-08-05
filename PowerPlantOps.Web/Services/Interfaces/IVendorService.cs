using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Vendors;
using PowerPlantOps.Web.ViewModels.Vendors;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Vendor business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IVendorService : IDisposable
    {
        /// <summary>
        /// Gets all Vendor records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Vendor records</returns>
        IEnumerable<Vendor> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Vendor by its identifier.
        /// </summary>
        /// <param name="id">The Vendor identifier</param>
        /// <returns>The Vendor entity or null if not found</returns>
        Vendor GetById(int id);

        /// <summary>
        /// Creates a new Vendor record.
        /// </summary>
        /// <param name="entity">The Vendor to create</param>
        /// <returns>The created Vendor with its new ID</returns>
        Vendor Create(Vendor entity);

        /// <summary>
        /// Updates an existing Vendor record.
        /// </summary>
        /// <param name="entity">The Vendor with updated values</param>
        /// <returns>The updated Vendor</returns>
        Vendor Update(Vendor entity);

        /// <summary>
        /// Soft-deletes a Vendor record.
        /// </summary>
        /// <param name="id">The Vendor identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Vendor records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Vendor records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Vendor records</returns>
        IEnumerable<Vendor> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Vendor records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Vendor> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Vendor entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Vendor entity);

        /// <summary>
        /// Gets paged results for Vendor.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Vendor records</returns>
        PagedResult<Vendor> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Vendor records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Vendor> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Vendor with the given ID exists.
        /// </summary>
        /// <param name="id">The Vendor identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Vendor records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
