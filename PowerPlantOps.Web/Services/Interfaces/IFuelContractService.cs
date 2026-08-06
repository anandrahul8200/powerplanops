using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.ViewModels.Fuel;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for FuelContract business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IFuelContractService : IDisposable
    {
        /// <summary>
        /// Gets all FuelContract records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of FuelContract records</returns>
        IEnumerable<FuelContract> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single FuelContract by its identifier.
        /// </summary>
        /// <param name="id">The FuelContract identifier</param>
        /// <returns>The FuelContract entity or null if not found</returns>
        FuelContract GetById(int id);

        /// <summary>
        /// Creates a new FuelContract record.
        /// </summary>
        /// <param name="entity">The FuelContract to create</param>
        /// <returns>The created FuelContract with its new ID</returns>
        FuelContract Create(FuelContract entity);

        /// <summary>
        /// Updates an existing FuelContract record.
        /// </summary>
        /// <param name="entity">The FuelContract with updated values</param>
        /// <returns>The updated FuelContract</returns>
        FuelContract Update(FuelContract entity);

        /// <summary>
        /// Soft-deletes a FuelContract record.
        /// </summary>
        /// <param name="id">The FuelContract identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of FuelContract records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches FuelContract records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching FuelContract records</returns>
        IEnumerable<FuelContract> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets FuelContract records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<FuelContract> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a FuelContract entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(FuelContract entity);

        /// <summary>
        /// Gets paged results for FuelContract.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of FuelContract records</returns>
        PagedResult<FuelContract> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports FuelContract records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<FuelContract> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a FuelContract with the given ID exists.
        /// </summary>
        /// <param name="id">The FuelContract identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for FuelContract records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
