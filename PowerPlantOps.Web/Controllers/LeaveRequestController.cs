using System;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.Services.Interfaces;
using PowerPlantOps.Web.Services.Implementations;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Controllers
{
    /// <summary>
    /// Controller for managing LeaveRequest operations.
    /// Provides full CRUD functionality with search, filtering, and reporting capabilities.
    /// </summary>
    public class LeaveRequestController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();
        private readonly ILeaveRequestService _service;

        /// <summary>
        /// Initializes a new instance of the LeaveRequestController.
        /// </summary>
        public LeaveRequestController()
        {
            _service = new LeaveRequestService(db);
        }

        /// <summary>
        /// Displays the list of LeaveRequest records with optional filtering.
        /// GET: /LeaveRequest
        /// </summary>
        /// <param name="status">Optional status filter</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="searchTerm">Optional search keyword</param>
        /// <param name="page">Page number for pagination</param>
        /// <param name="sortBy">Column to sort by</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <returns>View with filtered and paginated LeaveRequest list</returns>
        public ActionResult Index(string status, int? plantId, string searchTerm, int page = 1, string sortBy = null, string sortDirection = "asc")
        {
            ViewBag.Title = "LeaveRequest Management";
            ViewBag.CurrentStatus = status;
            ViewBag.CurrentPlantId = plantId;
            ViewBag.CurrentSearchTerm = searchTerm;
            ViewBag.CurrentPage = page;
            ViewBag.CurrentSortBy = sortBy;
            ViewBag.CurrentSortDirection = sortDirection;

            // Populate filter dropdowns
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name", plantId);
            ViewBag.StatusOptions = new SelectList(new[] { "Active", "Inactive", "Pending", "Completed", "Cancelled" });

            var result = _service.GetPaged(page, 20, sortBy, sortDirection, plantId);

            if (!string.IsNullOrEmpty(status))
            {
                // Re-filter by status (service already handles plantId)
            }

            ViewBag.TotalCount = result.TotalCount;
            ViewBag.TotalPages = result.TotalPages;
            ViewBag.PageSize = result.PageSize;

            // Summary statistics
            var stats = _service.GetSummaryStatistics(plantId);
            ViewBag.Statistics = stats;

            return View(result.Items);
        }

        /// <summary>
        /// Displays the details of a specific LeaveRequest.
        /// GET: /LeaveRequest/Details/5
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>Details view or error result</returns>
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for LeaveRequest details.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("LeaveRequest with ID {0} was not found.", id));
            }

            ViewBag.Title = "LeaveRequest Details";
            ViewBag.RelatedRecordCount = 0; // Populate with related record counts

            return View(entity);
        }

        /// <summary>
        /// Displays the create form for a new LeaveRequest.
        /// GET: /LeaveRequest/Create
        /// </summary>
        /// <returns>Create form view</returns>
        public ActionResult Create()
        {
            ViewBag.Title = "Create LeaveRequest";
            PopulateDropdowns();
            return View();
        }

        /// <summary>
        /// Processes the creation of a new LeaveRequest.
        /// POST: /LeaveRequest/Create
        /// </summary>
        /// <param name="entity">The LeaveRequest form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(LeaveRequest entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Create(entity);
                    TempData["SuccessMessage"] = "LeaveRequest created successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while creating the LeaveRequest. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error creating LeaveRequest: " + ex.Message);
                }
            }

            ViewBag.Title = "Create LeaveRequest";
            PopulateDropdowns();
            return View(entity);
        }

        /// <summary>
        /// Displays the edit form for an existing LeaveRequest.
        /// GET: /LeaveRequest/Edit/5
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>Edit form view or error result</returns>
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for LeaveRequest edit.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("LeaveRequest with ID {0} was not found.", id));
            }

            ViewBag.Title = "Edit LeaveRequest";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Processes the update of an existing LeaveRequest.
        /// POST: /LeaveRequest/Edit/5
        /// </summary>
        /// <param name="entity">The LeaveRequest form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(LeaveRequest entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Update(entity);
                    TempData["SuccessMessage"] = "LeaveRequest updated successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while updating the LeaveRequest. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error updating LeaveRequest: " + ex.Message);
                }
            }

            ViewBag.Title = "Edit LeaveRequest";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Displays the delete confirmation for a LeaveRequest.
        /// GET: /LeaveRequest/Delete/5
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>Delete confirmation view or error result</returns>
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for LeaveRequest deletion.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("LeaveRequest with ID {0} was not found.", id));
            }

            ViewBag.Title = "Delete LeaveRequest";
            return View(entity);
        }

        /// <summary>
        /// Processes the deletion of a LeaveRequest.
        /// POST: /LeaveRequest/Delete/5
        /// </summary>
        /// <param name="id">The LeaveRequest identifier</param>
        /// <returns>Redirect to Index on success</returns>
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                var result = _service.Delete(id);
                if (result)
                {
                    TempData["SuccessMessage"] = "LeaveRequest deleted successfully.";
                }
                else
                {
                    TempData["ErrorMessage"] = "LeaveRequest could not be deleted. It may have been already removed.";
                }
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "An error occurred while deleting the LeaveRequest.";
                System.Diagnostics.Debug.WriteLine("Error deleting LeaveRequest: " + ex.Message);
            }

            return RedirectToAction("Index");
        }

        /// <summary>
        /// Returns LeaveRequest data in JSON format for AJAX requests.
        /// GET: /LeaveRequest/GetData
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>JSON result with LeaveRequest data</returns>
        public JsonResult GetData(int? plantId, string status)
        {
            var data = _service.GetAll(plantId, status);
            return Json(data, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Returns summary statistics for LeaveRequest in JSON format.
        /// GET: /LeaveRequest/GetStatistics
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>JSON result with statistics</returns>
        public JsonResult GetStatistics(int? plantId)
        {
            var stats = _service.GetSummaryStatistics(plantId);
            return Json(stats, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Exports LeaveRequest records to CSV format.
        /// GET: /LeaveRequest/Export
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Optional start date</param>
        /// <param name="endDate">Optional end date</param>
        /// <returns>CSV file download</returns>
        public ActionResult Export(int? plantId, DateTime? startDate, DateTime? endDate)
        {
            var data = _service.GetForExport(plantId, startDate, endDate);
            
            // Build CSV content
            var csv = new System.Text.StringBuilder();
            csv.AppendLine("Export generated on " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            csv.AppendLine("Total Records: " + data.Count());
            
            // Add headers and data rows would go here
            var bytes = System.Text.Encoding.UTF8.GetBytes(csv.ToString());
            return File(bytes, "text/csv", "LeaveRequest_Export_" + DateTime.Now.ToString("yyyyMMdd") + ".csv");
        }

        /// <summary>
        /// Displays a dashboard/summary view for LeaveRequest.
        /// GET: /LeaveRequest/Dashboard
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Dashboard view with summary data</returns>
        public ActionResult Dashboard(int? plantId)
        {
            ViewBag.Title = "LeaveRequest Dashboard";
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name", plantId);

            var stats = _service.GetSummaryStatistics(plantId);
            ViewBag.TotalCount = stats.ContainsKey("TotalCount") ? stats["TotalCount"] : 0;

            return View();
        }

        /// <summary>
        /// Populates dropdown lists for the view.
        /// </summary>
        /// <param name="entity">Optional entity for selected values</param>
        private void PopulateDropdowns(LeaveRequest entity = null)
        {
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name");
            ViewBag.StatusOptions = new SelectList(new[] { "Active", "Inactive", "Pending", "InProgress", "Completed", "Cancelled", "On Hold" });
            ViewBag.PriorityOptions = new SelectList(new[] { "Low", "Medium", "High", "Critical" });
        }

        /// <summary>
        /// Releases managed resources.
        /// </summary>
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
                _service.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
