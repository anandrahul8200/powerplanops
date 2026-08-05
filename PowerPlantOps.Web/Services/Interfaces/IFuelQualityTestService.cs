using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Fuel;
using PowerPlantOps.Web.ViewModels.Fuel;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for FuelQualityTest business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IFuelQualityTestService : IDisposable
    {
        /// <summary>
        /// Gets all FuelQualityTest records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of FuelQualityTest records</returns>
        IEnumerable<FuelQualityTest> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single FuelQualityTest by its identifier.
        /// </summary>
        /// <param name="id">The FuelQualityTest identifier</param>
        /// <returns>The FuelQualityTest entity or null if not found</returns>
        FuelQualityTest GetById(int id);

        /// <summary>
        /// Creates a new FuelQualityTest record.
        /// </summary>
        /// <param name="entity">The FuelQualityTest to create</param>
        /// <returns>The created FuelQualityTest with its new ID</returns>
        FuelQualityTest Create(FuelQualityTest entity);

        /// <summary>
        /// Updates an existing FuelQualityTest record.
        /// </summary>
        /// <param name="entity">The FuelQualityTest with updated values</param>
        /// <returns>The updated FuelQualityTest</returns>
        FuelQualityTest Update(FuelQualityTest entity);

        /// <summary>
        /// Soft-deletes a FuelQualityTest record.
        /// </summary>
        /// <param name="id">The FuelQualityTest identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of FuelQualityTest records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches FuelQualityTest records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching FuelQualityTest records</returns>
        IEnumerable<FuelQualityTest> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets FuelQualityTest records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<FuelQualityTest> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a FuelQualityTest entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(FuelQualityTest entity);

        /// <summary>
        /// Gets paged results for FuelQualityTest.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of FuelQualityTest records</returns>
        PagedResult<FuelQualityTest> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports FuelQualityTest records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<FuelQualityTest> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a FuelQualityTest with the given ID exists.
        /// </summary>
        /// <param name="id">The FuelQualityTest identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for FuelQualityTest records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
