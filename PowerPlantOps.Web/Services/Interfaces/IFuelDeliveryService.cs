using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.ViewModels.Fuel;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for FuelDelivery business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IFuelDeliveryService : IDisposable
    {
        /// <summary>
        /// Gets all FuelDelivery records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of FuelDelivery records</returns>
        IEnumerable<FuelDelivery> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single FuelDelivery by its identifier.
        /// </summary>
        /// <param name="id">The FuelDelivery identifier</param>
        /// <returns>The FuelDelivery entity or null if not found</returns>
        FuelDelivery GetById(int id);

        /// <summary>
        /// Creates a new FuelDelivery record.
        /// </summary>
        /// <param name="entity">The FuelDelivery to create</param>
        /// <returns>The created FuelDelivery with its new ID</returns>
        FuelDelivery Create(FuelDelivery entity);

        /// <summary>
        /// Updates an existing FuelDelivery record.
        /// </summary>
        /// <param name="entity">The FuelDelivery with updated values</param>
        /// <returns>The updated FuelDelivery</returns>
        FuelDelivery Update(FuelDelivery entity);

        /// <summary>
        /// Soft-deletes a FuelDelivery record.
        /// </summary>
        /// <param name="id">The FuelDelivery identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of FuelDelivery records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches FuelDelivery records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching FuelDelivery records</returns>
        IEnumerable<FuelDelivery> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets FuelDelivery records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<FuelDelivery> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a FuelDelivery entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(FuelDelivery entity);

        /// <summary>
        /// Gets paged results for FuelDelivery.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of FuelDelivery records</returns>
        PagedResult<FuelDelivery> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports FuelDelivery records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<FuelDelivery> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a FuelDelivery with the given ID exists.
        /// </summary>
        /// <param name="id">The FuelDelivery identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for FuelDelivery records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
