using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.ViewModels.Fuel;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for FuelTank business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IFuelTankService : IDisposable
    {
        /// <summary>
        /// Gets all FuelTank records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of FuelTank records</returns>
        IEnumerable<FuelTank> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single FuelTank by its identifier.
        /// </summary>
        /// <param name="id">The FuelTank identifier</param>
        /// <returns>The FuelTank entity or null if not found</returns>
        FuelTank GetById(int id);

        /// <summary>
        /// Creates a new FuelTank record.
        /// </summary>
        /// <param name="entity">The FuelTank to create</param>
        /// <returns>The created FuelTank with its new ID</returns>
        FuelTank Create(FuelTank entity);

        /// <summary>
        /// Updates an existing FuelTank record.
        /// </summary>
        /// <param name="entity">The FuelTank with updated values</param>
        /// <returns>The updated FuelTank</returns>
        FuelTank Update(FuelTank entity);

        /// <summary>
        /// Soft-deletes a FuelTank record.
        /// </summary>
        /// <param name="id">The FuelTank identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of FuelTank records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches FuelTank records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching FuelTank records</returns>
        IEnumerable<FuelTank> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets FuelTank records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<FuelTank> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a FuelTank entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(FuelTank entity);

        /// <summary>
        /// Gets paged results for FuelTank.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of FuelTank records</returns>
        PagedResult<FuelTank> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports FuelTank records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<FuelTank> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a FuelTank with the given ID exists.
        /// </summary>
        /// <param name="id">The FuelTank identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for FuelTank records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
