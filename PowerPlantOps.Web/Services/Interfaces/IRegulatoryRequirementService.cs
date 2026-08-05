using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using PowerPlantOps.Web.Models.Compliance;
using PowerPlantOps.Web.ViewModels.Compliance;

namespace PowerPlantOps.Web.Services.Interfaces
{
    /// <summary>
    /// Service interface for RegulatoryRequirement business logic operations.
    /// Provides CRUD operations and specialized business methods.
    /// </summary>
    public interface IRegulatoryRequirementService : IDisposable
    {
        /// <summary>
        /// Gets all RegulatoryRequirement records with optional filtering.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Collection of RegulatoryRequirement records</returns>
        IEnumerable<RegulatoryRequirement> GetAll(int? plantId = null, string status = null);

        /// <summary>
        /// Gets a single RegulatoryRequirement by its identifier.
        /// </summary>
        /// <param name="id">The RegulatoryRequirement identifier</param>
        /// <returns>The RegulatoryRequirement entity or null if not found</returns>
        RegulatoryRequirement GetById(int id);

        /// <summary>
        /// Creates a new RegulatoryRequirement record.
        /// </summary>
        /// <param name="entity">The RegulatoryRequirement to create</param>
        /// <returns>The created RegulatoryRequirement with its new ID</returns>
        RegulatoryRequirement Create(RegulatoryRequirement entity);

        /// <summary>
        /// Updates an existing RegulatoryRequirement record.
        /// </summary>
        /// <param name="entity">The RegulatoryRequirement with updated values</param>
        /// <returns>The updated RegulatoryRequirement</returns>
        RegulatoryRequirement Update(RegulatoryRequirement entity);

        /// <summary>
        /// Soft-deletes a RegulatoryRequirement record.
        /// </summary>
        /// <param name="id">The RegulatoryRequirement identifier to delete</param>
        /// <returns>True if deletion succeeded</returns>
        bool Delete(int id);

        /// <summary>
        /// Gets the total count of RegulatoryRequirement records matching optional criteria.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Count of matching records</returns>
        int GetCount(int? plantId = null, string status = null);

        /// <summary>
        /// Searches RegulatoryRequirement records by keyword.
        /// </summary>
        /// <param name="searchTerm">The search keyword</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching RegulatoryRequirement records</returns>
        IEnumerable<RegulatoryRequirement> Search(string searchTerm, int? plantId = null);

        /// <summary>
        /// Gets RegulatoryRequirement records created within a date range.
        /// </summary>
        /// <param name="startDate">Start date inclusive</param>
        /// <param name="endDate">End date inclusive</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        IEnumerable<RegulatoryRequirement> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null);

        /// <summary>
        /// Validates a RegulatoryRequirement entity for business rules.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation errors, empty if valid</returns>
        IList<string> Validate(RegulatoryRequirement entity);

        /// <summary>
        /// Gets paged results for RegulatoryRequirement.
        /// </summary>
        /// <param name="page">Page number (1-based)</param>
        /// <param name="pageSize">Number of records per page</param>
        /// <param name="sortBy">Sort column name</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Paged collection of RegulatoryRequirement records</returns>
        PagedResult<RegulatoryRequirement> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null);

        /// <summary>
        /// Exports RegulatoryRequirement records to a flat structure for reporting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date filter</param>
        /// <param name="endDate">Optional end date filter</param>
        /// <returns>Exportable data collection</returns>
        IEnumerable<RegulatoryRequirement> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null);

        /// <summary>
        /// Checks if a RegulatoryRequirement with the given ID exists.
        /// </summary>
        /// <param name="id">The RegulatoryRequirement identifier</param>
        /// <returns>True if the entity exists</returns>
        bool Exists(int id);

        /// <summary>
        /// Gets summary statistics for RegulatoryRequirement records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics dictionary</returns>
        Dictionary<string, object> GetSummaryStatistics(int? plantId = null);
    }
}
