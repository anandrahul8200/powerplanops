using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for IncidentInvestigation business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IIncidentInvestigationService : IDisposable
    {
        /// <summary>
        /// Gets all IncidentInvestigation records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of IncidentInvestigation records</returns>
        IEnumerable<IncidentInvestigation> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single IncidentInvestigation by its identifier.
        /// </summary>
        /// <param name="id">The IncidentInvestigation identifier</param>
        /// <returns>The IncidentInvestigation entity or null if not found</returns>
        IncidentInvestigation GetById(int id);

        /// <summary>
        /// Creates a new IncidentInvestigation record.
        /// </summary>
        /// <param name="entity">The IncidentInvestigation to create</param>
        /// <returns>The created IncidentInvestigation with its new ID</returns>
        IncidentInvestigation Create(IncidentInvestigation entity);

        /// <summary>
        /// Updates an existing IncidentInvestigation record.
        /// </summary>
        /// <param name="entity">The IncidentInvestigation with updated values</param>
        /// <returns>The updated IncidentInvestigation</returns>
        IncidentInvestigation Update(IncidentInvestigation entity);

        /// <summary>
        /// Soft-deletes a IncidentInvestigation record.
        /// </summary>
        /// <param name="id">The IncidentInvestigation identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of IncidentInvestigation records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches IncidentInvestigation records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching IncidentInvestigation records</returns>
        IEnumerable<IncidentInvestigation> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets IncidentInvestigation records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<IncidentInvestigation> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a IncidentInvestigation entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(IncidentInvestigation entity);

        /// <summary>
        /// Gets paged results for IncidentInvestigation.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of IncidentInvestigation records</returns>
        PagedResult<IncidentInvestigation> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports IncidentInvestigation records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<IncidentInvestigation> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a IncidentInvestigation with the given ID exists.
        /// </summary>
        /// <param name="id">The IncidentInvestigation identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for IncidentInvestigation records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
