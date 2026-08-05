using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.ViewModels.Environmental;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for EnvironmentalReading business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IEnvironmentalReadingService : IDisposable
    {
        /// <summary>
        /// Gets all EnvironmentalReading records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of EnvironmentalReading records</returns>
        IEnumerable<EnvironmentalReading> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single EnvironmentalReading by its identifier.
        /// </summary>
        /// <param name="id">The EnvironmentalReading identifier</param>
        /// <returns>The EnvironmentalReading entity or null if not found</returns>
        EnvironmentalReading GetById(int id);

        /// <summary>
        /// Creates a new EnvironmentalReading record.
        /// </summary>
        /// <param name="entity">The EnvironmentalReading to create</param>
        /// <returns>The created EnvironmentalReading with its new ID</returns>
        EnvironmentalReading Create(EnvironmentalReading entity);

        /// <summary>
        /// Updates an existing EnvironmentalReading record.
        /// </summary>
        /// <param name="entity">The EnvironmentalReading with updated values</param>
        /// <returns>The updated EnvironmentalReading</returns>
        EnvironmentalReading Update(EnvironmentalReading entity);

        /// <summary>
        /// Soft-deletes a EnvironmentalReading record.
        /// </summary>
        /// <param name="id">The EnvironmentalReading identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of EnvironmentalReading records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches EnvironmentalReading records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching EnvironmentalReading records</returns>
        IEnumerable<EnvironmentalReading> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets EnvironmentalReading records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<EnvironmentalReading> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a EnvironmentalReading entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(EnvironmentalReading entity);

        /// <summary>
        /// Gets paged results for EnvironmentalReading.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of EnvironmentalReading records</returns>
        PagedResult<EnvironmentalReading> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports EnvironmentalReading records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<EnvironmentalReading> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a EnvironmentalReading with the given ID exists.
        /// </summary>
        /// <param name="id">The EnvironmentalReading identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for EnvironmentalReading records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
