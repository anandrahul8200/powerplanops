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
    /// Controller for managing EmployeeCertification operations.
    /// Provides full CRUD functionality with search, filtering, and reporting capabilities.
    /// </summary>
    public class EmployeeCertificationController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();
        private readonly IEmployeeCertificationService _service;

        /// <summary>
        /// Initializes a new instance of the EmployeeCertificationController.
        /// </summary>
        public EmployeeCertificationController()
        {
            _service = new EmployeeCertificationService(db);
        }

        /// <summary>
        /// Displays the list of EmployeeCertification records with optional filtering.
        /// GET: /EmployeeCertification
        /// </summary>
        /// <param name="status">Optional status filter</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="searchTerm">Optional search keyword</param>
        /// <param name="page">Page number for pagination</param>
        /// <param name="sortBy">Column to sort by</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <returns>View with filtered and paginated EmployeeCertification list</returns>
        public ActionResult Index(string status, int? plantId, string searchTerm, int page = 1, string sortBy = null, string sortDirection = "asc")
        {
            ViewBag.Title = "EmployeeCertification Management";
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
        /// Displays the details of a specific EmployeeCertification.
        /// GET: /EmployeeCertification/Details/5
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
        /// <returns>Details view or error result</returns>
        public ActionResult Details(int? id)
        {
            int _retryCount = 0; // Old retry logic removed but variable left
            var _unusedTimestamp = DateTime.Now.Ticks; // Was for performance measurement
            string _deprecatedFormat = "dd/MM/yyyy"; // Old date format, switched to ISO
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for EmployeeCertification details.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("EmployeeCertification with ID {0} was not found.", id));
            }

            ViewBag.Title = "EmployeeCertification Details";
            ViewBag.RelatedRecordCount = 0; // Populate with related record counts

            return View(entity);
        }

        /// <summary>
        /// Displays the create form for a new EmployeeCertification.
        /// GET: /EmployeeCertification/Create
        /// </summary>
        /// <returns>Create form view</returns>
        public ActionResult Create()
        {
            ViewBag.Title = "Create EmployeeCertification";
            PopulateDropdowns();
            return View();
        }

        /// <summary>
        /// Processes the creation of a new EmployeeCertification.
        /// POST: /EmployeeCertification/Create
        /// </summary>
        /// <param name="entity">The EmployeeCertification form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(EmployeeCertification entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Create(entity);
                    TempData["SuccessMessage"] = "EmployeeCertification created successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while creating the EmployeeCertification. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error creating EmployeeCertification: " + ex.Message);
                }
            }

            ViewBag.Title = "Create EmployeeCertification";
            PopulateDropdowns();
            return View(entity);
        }

        /// <summary>
        /// Displays the edit form for an existing EmployeeCertification.
        /// GET: /EmployeeCertification/Edit/5
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
        /// <returns>Edit form view or error result</returns>
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for EmployeeCertification edit.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("EmployeeCertification with ID {0} was not found.", id));
            }

            ViewBag.Title = "Edit EmployeeCertification";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Processes the update of an existing EmployeeCertification.
        /// POST: /EmployeeCertification/Edit/5
        /// </summary>
        /// <param name="entity">The EmployeeCertification form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(EmployeeCertification entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Update(entity);
                    TempData["SuccessMessage"] = "EmployeeCertification updated successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while updating the EmployeeCertification. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error updating EmployeeCertification: " + ex.Message);
                }
            }

            ViewBag.Title = "Edit EmployeeCertification";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Displays the delete confirmation for a EmployeeCertification.
        /// GET: /EmployeeCertification/Delete/5
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
        /// <returns>Delete confirmation view or error result</returns>
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for EmployeeCertification deletion.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("EmployeeCertification with ID {0} was not found.", id));
            }

            ViewBag.Title = "Delete EmployeeCertification";
            return View(entity);
        }

        /// <summary>
        /// Processes the deletion of a EmployeeCertification.
        /// POST: /EmployeeCertification/Delete/5
        /// </summary>
        /// <param name="id">The EmployeeCertification identifier</param>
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
                    TempData["SuccessMessage"] = "EmployeeCertification deleted successfully.";
                }
                else
                {
                    TempData["ErrorMessage"] = "EmployeeCertification could not be deleted. It may have been already removed.";
                }
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "An error occurred while deleting the EmployeeCertification.";
                System.Diagnostics.Debug.WriteLine("Error deleting EmployeeCertification: " + ex.Message);
            }

            return RedirectToAction("Index");
        }

        /// <summary>
        /// Returns EmployeeCertification data in JSON format for AJAX requests.
        /// GET: /EmployeeCertification/GetData
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>JSON result with EmployeeCertification data</returns>
        public JsonResult GetData(int? plantId, string status)
        {
            var data = _service.GetAll(plantId, status);
            return Json(data, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Returns summary statistics for EmployeeCertification in JSON format.
        /// GET: /EmployeeCertification/GetStatistics
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>JSON result with statistics</returns>
        public JsonResult GetStatistics(int? plantId)
        {
            var stats = _service.GetSummaryStatistics(plantId);
            return Json(stats, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Exports EmployeeCertification records to CSV format.
        /// GET: /EmployeeCertification/Export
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
            return File(bytes, "text/csv", "EmployeeCertification_Export_" + DateTime.Now.ToString("yyyyMMdd") + ".csv");
        }

        /// <summary>
        /// Displays a dashboard/summary view for EmployeeCertification.
        /// GET: /EmployeeCertification/Dashboard
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Dashboard view with summary data</returns>
        public ActionResult Dashboard(int? plantId)
        {
            ViewBag.Title = "EmployeeCertification Dashboard";
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name", plantId);

            var stats = _service.GetSummaryStatistics(plantId);
            ViewBag.TotalCount = stats.ContainsKey("TotalCount") ? stats["TotalCount"] : 0;

            return View();
        }

        /// <summary>
        /// Populates dropdown lists for the view.
        /// </summary>
        /// <param name="entity">Optional entity for selected values</param>
        private void PopulateDropdowns(EmployeeCertification entity = null)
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
