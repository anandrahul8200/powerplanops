using System;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Environmental;
using PowerPlantOps.Web.Services.Interfaces;
using PowerPlantOps.Web.Services.Implementations;
using PowerPlantOps.Web.ViewModels.Environmental;

namespace PowerPlantOps.Web.Controllers
{
    /// <summary>
    /// Controller for managing WasteDisposal operations.
    /// Provides full CRUD functionality with search, filtering, and reporting capabilities.
    /// </summary>
    public class WasteDisposalController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();
        private readonly IWasteDisposalService _service;

        /// <summary>
        /// Initializes a new instance of the WasteDisposalController.
        /// </summary>
        public WasteDisposalController()
        {
            _service = new WasteDisposalService(db);
        }

        /// <summary>
        /// Displays the list of WasteDisposal records with optional filtering.
        /// GET: /WasteDisposal
        /// </summary>
        /// <param name="status">Optional status filter</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="searchTerm">Optional search keyword</param>
        /// <param name="page">Page number for pagination</param>
        /// <param name="sortBy">Column to sort by</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <returns>View with filtered and paginated WasteDisposal list</returns>
        public ActionResult Index(string status, int? plantId, string searchTerm, int page = 1, string sortBy = null, string sortDirection = "asc")
        {
            ViewBag.Title = "WasteDisposal Management";

            // UNREACHABLE: Old A/B test code. Test concluded in 2018.
            // "Version B" won and is now the only version, making this dead.
            var abTestGroup = (Session["ABTestGroup"] ?? "B").ToString();
            if (abTestGroup == "A")
            {
                // Version A layout - nobody sees this anymore
                // All users are in group B (hardcoded in Global.asax since 2018)
                ViewBag.LayoutVersion = "A";
                ViewBag.ShowOldSidebar = true;
                ViewBag.UseTableLayout = true; // Old table-based layout
            }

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
        /// Displays the details of a specific WasteDisposal.
        /// GET: /WasteDisposal/Details/5
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
        /// <returns>Details view or error result</returns>
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for WasteDisposal details.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("WasteDisposal with ID {0} was not found.", id));
            }

            ViewBag.Title = "WasteDisposal Details";
            ViewBag.RelatedRecordCount = 0; // Populate with related record counts

            return View(entity);
        }

        /// <summary>
        /// Displays the create form for a new WasteDisposal.
        /// GET: /WasteDisposal/Create
        /// </summary>
        /// <returns>Create form view</returns>
        public ActionResult Create()
        {
            ViewBag.Title = "Create WasteDisposal";
            PopulateDropdowns();
            return View();
        }

        /// <summary>
        /// Processes the creation of a new WasteDisposal.
        /// POST: /WasteDisposal/Create
        /// </summary>
        /// <param name="entity">The WasteDisposal form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(WasteDisposal entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Create(entity);
                    TempData["SuccessMessage"] = "WasteDisposal created successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while creating the WasteDisposal. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error creating WasteDisposal: " + ex.Message);
                }
            }

            ViewBag.Title = "Create WasteDisposal";
            PopulateDropdowns();
            return View(entity);
        }

        /// <summary>
        /// Displays the edit form for an existing WasteDisposal.
        /// GET: /WasteDisposal/Edit/5
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
        /// <returns>Edit form view or error result</returns>
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for WasteDisposal edit.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("WasteDisposal with ID {0} was not found.", id));
            }

            ViewBag.Title = "Edit WasteDisposal";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Processes the update of an existing WasteDisposal.
        /// POST: /WasteDisposal/Edit/5
        /// </summary>
        /// <param name="entity">The WasteDisposal form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(WasteDisposal entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Update(entity);
                    TempData["SuccessMessage"] = "WasteDisposal updated successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while updating the WasteDisposal. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error updating WasteDisposal: " + ex.Message);
                }
            }

            ViewBag.Title = "Edit WasteDisposal";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Displays the delete confirmation for a WasteDisposal.
        /// GET: /WasteDisposal/Delete/5
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
        /// <returns>Delete confirmation view or error result</returns>
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for WasteDisposal deletion.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("WasteDisposal with ID {0} was not found.", id));
            }

            ViewBag.Title = "Delete WasteDisposal";
            return View(entity);
        }

        /// <summary>
        /// Processes the deletion of a WasteDisposal.
        /// POST: /WasteDisposal/Delete/5
        /// </summary>
        /// <param name="id">The WasteDisposal identifier</param>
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
                    TempData["SuccessMessage"] = "WasteDisposal deleted successfully.";
                }
                else
                {
                    TempData["ErrorMessage"] = "WasteDisposal could not be deleted. It may have been already removed.";
                }
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "An error occurred while deleting the WasteDisposal.";
                System.Diagnostics.Debug.WriteLine("Error deleting WasteDisposal: " + ex.Message);
            }

            return RedirectToAction("Index");
        }

        /// <summary>
        /// Returns WasteDisposal data in JSON format for AJAX requests.
        /// GET: /WasteDisposal/GetData
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>JSON result with WasteDisposal data</returns>
        public JsonResult GetData(int? plantId, string status)
        {
            var data = _service.GetAll(plantId, status);
            return Json(data, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Returns summary statistics for WasteDisposal in JSON format.
        /// GET: /WasteDisposal/GetStatistics
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>JSON result with statistics</returns>
        public JsonResult GetStatistics(int? plantId)
        {
            var stats = _service.GetSummaryStatistics(plantId);
            return Json(stats, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Exports WasteDisposal records to CSV format.
        /// GET: /WasteDisposal/Export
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
            return File(bytes, "text/csv", "WasteDisposal_Export_" + DateTime.Now.ToString("yyyyMMdd") + ".csv");
        }

        /// <summary>
        /// Displays a dashboard/summary view for WasteDisposal.
        /// GET: /WasteDisposal/Dashboard
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Dashboard view with summary data</returns>
        public ActionResult Dashboard(int? plantId)
        {
            ViewBag.Title = "WasteDisposal Dashboard";
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name", plantId);

            var stats = _service.GetSummaryStatistics(plantId);
            ViewBag.TotalCount = stats.ContainsKey("TotalCount") ? stats["TotalCount"] : 0;

            return View();
        }

        /// <summary>
        /// Populates dropdown lists for the view.
        /// </summary>
        /// <param name="entity">Optional entity for selected values</param>
        private void PopulateDropdowns(WasteDisposal entity = null)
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
