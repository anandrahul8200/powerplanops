using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Web.Http;
using System.Web.Http.Description;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Assets;
using PowerPlantOps.Web.Services.Interfaces;
using PowerPlantOps.Web.Services.Implementations;
using PowerPlantOps.Web.ViewModels.Assets;

namespace PowerPlantOps.Web.Controllers.Api
{
    /// <summary>
    /// Web API controller for AssetMaintenanceHistory operations.
    /// Provides RESTful endpoints for CRUD operations, search, filtering, and reporting.
    /// Base URL: /api/assetmaintenancehistory
    /// </summary>
    [RoutePrefix("api/assetmaintenancehistory")]
    public class AssetMaintenanceHistoryApiController : ApiController
    {
        private readonly IAssetMaintenanceHistoryService _service;
        private readonly PowerPlantDbContext _db;

        /// <summary>
        /// Initializes the API controller with service dependency.
        /// </summary>
        public AssetMaintenanceHistoryApiController()
        {
            _db = new PowerPlantDbContext();
            _service = new AssetMaintenanceHistoryService(_db);
        }

        /// <summary>
        /// Gets all AssetMaintenanceHistory records with optional filtering and pagination.
        /// </summary>
        /// <param name="plantId">Filter by plant ID</param>
        /// <param name="status">Filter by status</param>
        /// <param name="page">Page number (default: 1)</param>
        /// <param name="pageSize">Items per page (default: 20, max: 100)</param>
        /// <param name="sortBy">Sort column</param>
        /// <param name="sortDir">Sort direction (asc/desc)</param>
        /// <returns>Paginated list of AssetMaintenanceHistory records</returns>
        /// <response code="200">Returns the list of records</response>
        [HttpGet]
        [Route("")]
        [ResponseType(typeof(PagedResult<AssetMaintenanceHistory>))]
        public IHttpActionResult GetAll(int? plantId = null, string status = null, 
            int page = 1, int pageSize = 20, string sortBy = null, string sortDir = "desc")
        {
            try
            {
                if (page < 1) page = 1;
                if (pageSize < 1) pageSize = 20;
                if (pageSize > 100) pageSize = 100;

                var result = _service.GetPaged(page, pageSize, sortBy, sortDir, plantId);
                
                return Ok(new
                {
                    data = result.Items,
                    pagination = new
                    {
                        currentPage = result.PageNumber,
                        pageSize = result.PageSize,
                        totalCount = result.TotalCount,
                        totalPages = result.TotalPages,
                        hasPrevious = result.HasPreviousPage,
                        hasNext = result.HasNextPage
                    }
                });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error retrieving AssetMaintenanceHistory records: " + ex.Message));
            }
        }

        /// <summary>
        /// Gets a single AssetMaintenanceHistory by ID.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <returns>The AssetMaintenanceHistory record</returns>
        /// <response code="200">Returns the record</response>
        /// <response code="404">If the record is not found</response>
        [HttpGet]
        [Route("{id:int}")]
        [ResponseType(typeof(AssetMaintenanceHistory))]
        public IHttpActionResult GetById(int id)
        {
            try
            {
                var entity = _service.GetById(id);
                if (entity == null)
                {
                    return NotFound();
                }
                return Ok(entity);
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error retrieving AssetMaintenanceHistory: " + ex.Message));
            }
        }

        /// <summary>
        /// Creates a new AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="entity">The AssetMaintenanceHistory data</param>
        /// <returns>The created AssetMaintenanceHistory with its new ID</returns>
        /// <response code="201">Record created successfully</response>
        /// <response code="400">If the data is invalid</response>
        [HttpPost]
        [Route("")]
        [ResponseType(typeof(AssetMaintenanceHistory))]
        public IHttpActionResult Create(AssetMaintenanceHistory entity)
        {
            try
            {
                if (entity == null)
                {
                    return BadRequest("Request body cannot be null.");
                }

                if (!ModelState.IsValid)
                {
                    return BadRequest(ModelState);
                }

                var validationErrors = _service.Validate(entity);
                if (validationErrors.Any())
                {
                    return BadRequest(string.Join("; ", validationErrors));
                }

                var created = _service.Create(entity);
                return CreatedAtRoute("DefaultApi", new { id = 0 }, created);
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error creating AssetMaintenanceHistory: " + ex.Message));
            }
        }

        /// <summary>
        /// Updates an existing AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <param name="entity">The updated AssetMaintenanceHistory data</param>
        /// <returns>The updated AssetMaintenanceHistory</returns>
        /// <response code="200">Record updated successfully</response>
        /// <response code="400">If the data is invalid</response>
        /// <response code="404">If the record is not found</response>
        [HttpPut]
        [Route("{id:int}")]
        [ResponseType(typeof(AssetMaintenanceHistory))]
        public IHttpActionResult Update(int id, AssetMaintenanceHistory entity)
        {
            try
            {
                if (entity == null)
                {
                    return BadRequest("Request body cannot be null.");
                }

                if (!ModelState.IsValid)
                {
                    return BadRequest(ModelState);
                }

                if (!_service.Exists(id))
                {
                    return NotFound();
                }

                var validationErrors = _service.Validate(entity);
                if (validationErrors.Any())
                {
                    return BadRequest(string.Join("; ", validationErrors));
                }

                var updated = _service.Update(entity);
                return Ok(updated);
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error updating AssetMaintenanceHistory: " + ex.Message));
            }
        }

        /// <summary>
        /// Deletes a AssetMaintenanceHistory record.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <returns>No content on success</returns>
        /// <response code="204">Record deleted successfully</response>
        /// <response code="404">If the record is not found</response>
        [HttpDelete]
        [Route("{id:int}")]
        public IHttpActionResult Delete(int id)
        {
            try
            {
                if (!_service.Exists(id))
                {
                    return NotFound();
                }

                var result = _service.Delete(id);
                if (result)
                {
                    return StatusCode(HttpStatusCode.NoContent);
                }
                return InternalServerError(new Exception("Failed to delete the record."));
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error deleting AssetMaintenanceHistory: " + ex.Message));
            }
        }

        /// <summary>
        /// Searches AssetMaintenanceHistory records by keyword.
        /// </summary>
        /// <param name="q">Search query</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Matching records</returns>
        [HttpGet]
        [Route("search")]
        [ResponseType(typeof(IEnumerable<AssetMaintenanceHistory>))]
        public IHttpActionResult Search(string q, int? plantId = null)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(q))
                {
                    return BadRequest("Search query cannot be empty.");
                }

                var results = _service.Search(q, plantId);
                return Ok(new
                {
                    query = q,
                    count = results.Count(),
                    results = results
                });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error searching AssetMaintenanceHistory: " + ex.Message));
            }
        }

        /// <summary>
        /// Gets AssetMaintenanceHistory statistics/summary.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Summary statistics</returns>
        [HttpGet]
        [Route("statistics")]
        public IHttpActionResult GetStatistics(int? plantId = null)
        {
            try
            {
                var stats = _service.GetSummaryStatistics(plantId);
                return Ok(stats);
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error getting statistics: " + ex.Message));
            }
        }

        /// <summary>
        /// Gets AssetMaintenanceHistory records within a date range.
        /// </summary>
        /// <param name="startDate">Start date (inclusive)</param>
        /// <param name="endDate">End date (inclusive)</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Records within the date range</returns>
        [HttpGet]
        [Route("bydate")]
        [ResponseType(typeof(IEnumerable<AssetMaintenanceHistory>))]
        public IHttpActionResult GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null)
        {
            try
            {
                if (startDate > endDate)
                {
                    return BadRequest("Start date must be before or equal to end date.");
                }

                var results = _service.GetByDateRange(startDate, endDate, plantId);
                return Ok(new
                {
                    startDate = startDate.ToString("yyyy-MM-dd"),
                    endDate = endDate.ToString("yyyy-MM-dd"),
                    count = results.Count(),
                    results = results
                });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error getting records by date range: " + ex.Message));
            }
        }

        /// <summary>
        /// Gets the count of AssetMaintenanceHistory records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>Record count</returns>
        [HttpGet]
        [Route("count")]
        public IHttpActionResult GetCount(int? plantId = null, string status = null)
        {
            try
            {
                var count = _service.GetCount(plantId, status);
                return Ok(new { count = count });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error getting count: " + ex.Message));
            }
        }

        /// <summary>
        /// Checks if a AssetMaintenanceHistory record exists.
        /// </summary>
        /// <param name="id">The AssetMaintenanceHistory identifier</param>
        /// <returns>Boolean indicating existence</returns>
        [HttpGet]
        [Route("{id:int}/exists")]
        public IHttpActionResult Exists(int id)
        {
            try
            {
                var exists = _service.Exists(id);
                return Ok(new { exists = exists });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error checking existence: " + ex.Message));
            }
        }

        /// <summary>
        /// Exports AssetMaintenanceHistory records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date</param>
        /// <param name="endDate">Optional end date</param>
        /// <param name="format">Export format (json/csv)</param>
        /// <returns>Exported data</returns>
        [HttpGet]
        [Route("export")]
        public IHttpActionResult Export(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null, string format = "json")
        {
            try
            {
                var data = _service.GetForExport(plantId, startDate, endDate);
                
                if (format?.ToLower() == "csv")
                {
                    // Return as CSV
                    var csv = "AssetMaintenanceHistory Export\nGenerated: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "\n";
                    csv += "Total Records: " + data.Count() + "\n";
                    return Ok(csv);
                }

                return Ok(new
                {
                    exportDate = DateTime.Now,
                    format = format,
                    recordCount = data.Count(),
                    data = data
                });
            }
            catch (Exception ex)
            {
                return InternalServerError(new Exception("Error exporting data: " + ex.Message));
            }
        }

        /// <summary>
        /// Releases managed resources.
        /// </summary>
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                _service.Dispose();
                _db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
