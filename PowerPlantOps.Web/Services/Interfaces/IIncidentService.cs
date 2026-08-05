using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for Incident business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IIncidentService : IDisposable
    {
        /// <summary>
        /// Gets all Incident records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of Incident records</returns>
        IEnumerable<Incident> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single Incident by its identifier.
        /// </summary>
        /// <param name="id">The Incident identifier</param>
        /// <returns>The Incident entity or null if not found</returns>
        Incident GetById(int id);

        /// <summary>
        /// Creates a new Incident record.
        /// </summary>
        /// <param name="entity">The Incident to create</param>
        /// <returns>The created Incident with its new ID</returns>
        Incident Create(Incident entity);

        /// <summary>
        /// Updates an existing Incident record.
        /// </summary>
        /// <param name="entity">The Incident with updated values</param>
        /// <returns>The updated Incident</returns>
        Incident Update(Incident entity);

        /// <summary>
        /// Soft-deletes a Incident record.
        /// </summary>
        /// <param name="id">The Incident identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of Incident records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches Incident records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching Incident records</returns>
        IEnumerable<Incident> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets Incident records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<Incident> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a Incident entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(Incident entity);

        /// <summary>
        /// Gets paged results for Incident.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of Incident records</returns>
        PagedResult<Incident> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports Incident records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<Incident> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a Incident with the given ID exists.
        /// </summary>
        /// <param name="id">The Incident identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for Incident records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
