using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.ViewModels.Fuel;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for FuelConsumption business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IFuelConsumptionService : IDisposable
    {
        /// <summary>
        /// Gets all FuelConsumption records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of FuelConsumption records</returns>
        IEnumerable<FuelConsumption> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single FuelConsumption by its identifier.
        /// </summary>
        /// <param name="id">The FuelConsumption identifier</param>
        /// <returns>The FuelConsumption entity or null if not found</returns>
        FuelConsumption GetById(int id);

        /// <summary>
        /// Creates a new FuelConsumption record.
        /// </summary>
        /// <param name="entity">The FuelConsumption to create</param>
        /// <returns>The created FuelConsumption with its new ID</returns>
        FuelConsumption Create(FuelConsumption entity);

        /// <summary>
        /// Updates an existing FuelConsumption record.
        /// </summary>
        /// <param name="entity">The FuelConsumption with updated values</param>
        /// <returns>The updated FuelConsumption</returns>
        FuelConsumption Update(FuelConsumption entity);

        /// <summary>
        /// Soft-deletes a FuelConsumption record.
        /// </summary>
        /// <param name="id">The FuelConsumption identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of FuelConsumption records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches FuelConsumption records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching FuelConsumption records</returns>
        IEnumerable<FuelConsumption> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets FuelConsumption records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<FuelConsumption> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a FuelConsumption entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(FuelConsumption entity);

        /// <summary>
        /// Gets paged results for FuelConsumption.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of FuelConsumption records</returns>
        PagedResult<FuelConsumption> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports FuelConsumption records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<FuelConsumption> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a FuelConsumption with the given ID exists.
        /// </summary>
        /// <param name="id">The FuelConsumption identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for FuelConsumption records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
