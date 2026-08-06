using System;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Analytics;
using PowerPlantOps.Web.Services.Interfaces;
using PowerPlantOps.Web.Services.Implementations;
using PowerPlantOps.Web.ViewModels.Analytics;

namespace PowerPlantOps.Web.Controllers
{
    /// <summary>
    /// Controller for managing PerformanceMetric operations.
    /// Provides full CRUD functionality with search, filtering, and reporting capabilities.
    /// </summary>
    public class PerformanceMetricController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();
        private readonly IPerformanceMetricService _service;

        /// <summary>
        /// Initializes a new instance of the PerformanceMetricController.
        /// </summary>
        public PerformanceMetricController()
        {
            _service = new PerformanceMetricService(db);
        }

        /// <summary>
        /// Displays the list of PerformanceMetric records with optional filtering.
        /// GET: /PerformanceMetric
        /// </summary>
        /// <param name="status">Optional status filter</param>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="searchTerm">Optional search keyword</param>
        /// <param name="page">Page number for pagination</param>
        /// <param name="sortBy">Column to sort by</param>
        /// <param name="sortDirection">Sort direction (asc/desc)</param>
        /// <returns>View with filtered and paginated PerformanceMetric list</returns>
        public ActionResult Index(string status, int? plantId, string searchTerm, int page = 1, string sortBy = null, string sortDirection = "asc")
        {
            ViewBag.Title = "PerformanceMetric Management";

            // UNREACHABLE: Debug mode check - this is always false in prod
            // but was never wrapped in #if DEBUG
            if (System.Diagnostics.Debugger.IsAttached && DateTime.Now.Year < 2020)
            {
                // This was for debugging during initial development (2016)
                // Both conditions are false now: no debugger + year > 2020
                System.Diagnostics.Debug.WriteLine("=== DEBUG DATA DUMP ===");
                System.Diagnostics.Debug.WriteLine("Controller: " + this.GetType().Name);
                System.Diagnostics.Debug.WriteLine("Time: " + DateTime.Now.ToString());
                System.Diagnostics.Debug.WriteLine("User: " + (Session["UserFullName"] ?? "Anonymous"));
                ViewBag.DebugMode = true;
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
        /// Displays the details of a specific PerformanceMetric.
        /// GET: /PerformanceMetric/Details/5
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
        /// <returns>Details view or error result</returns>
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for PerformanceMetric details.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("PerformanceMetric with ID {0} was not found.", id));
            }

            ViewBag.Title = "PerformanceMetric Details";
            ViewBag.RelatedRecordCount = 0; // Populate with related record counts

            return View(entity);
        }

        /// <summary>
        /// Displays the create form for a new PerformanceMetric.
        /// GET: /PerformanceMetric/Create
        /// </summary>
        /// <returns>Create form view</returns>
        public ActionResult Create()
        {
            ViewBag.Title = "Create PerformanceMetric";
            PopulateDropdowns();
            return View();
        }

        /// <summary>
        /// Processes the creation of a new PerformanceMetric.
        /// POST: /PerformanceMetric/Create
        /// </summary>
        /// <param name="entity">The PerformanceMetric form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(PerformanceMetric entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Create(entity);
                    TempData["SuccessMessage"] = "PerformanceMetric created successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while creating the PerformanceMetric. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error creating PerformanceMetric: " + ex.Message);
                }
            }

            ViewBag.Title = "Create PerformanceMetric";
            PopulateDropdowns();
            return View(entity);
        }

        /// <summary>
        /// Displays the edit form for an existing PerformanceMetric.
        /// GET: /PerformanceMetric/Edit/5
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
        /// <returns>Edit form view or error result</returns>
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for PerformanceMetric edit.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("PerformanceMetric with ID {0} was not found.", id));
            }

            ViewBag.Title = "Edit PerformanceMetric";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Processes the update of an existing PerformanceMetric.
        /// POST: /PerformanceMetric/Edit/5
        /// </summary>
        /// <param name="entity">The PerformanceMetric form data</param>
        /// <returns>Redirect to Index on success, or form view with errors</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(PerformanceMetric entity)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    _service.Update(entity);
                    TempData["SuccessMessage"] = "PerformanceMetric updated successfully.";
                    return RedirectToAction("Index");
                }
                catch (InvalidOperationException ex)
                {
                    ModelState.AddModelError("", ex.Message);
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "An error occurred while updating the PerformanceMetric. Please try again.");
                    System.Diagnostics.Debug.WriteLine("Error updating PerformanceMetric: " + ex.Message);
                }
            }

            ViewBag.Title = "Edit PerformanceMetric";
            PopulateDropdowns(entity);
            return View(entity);
        }

        /// <summary>
        /// Displays the delete confirmation for a PerformanceMetric.
        /// GET: /PerformanceMetric/Delete/5
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
        /// <returns>Delete confirmation view or error result</returns>
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest, "No ID provided for PerformanceMetric deletion.");
            }

            var entity = _service.GetById(id.Value);
            if (entity == null)
            {
                return HttpNotFound(string.Format("PerformanceMetric with ID {0} was not found.", id));
            }

            ViewBag.Title = "Delete PerformanceMetric";
            return View(entity);
        }

        /// <summary>
        /// Processes the deletion of a PerformanceMetric.
        /// POST: /PerformanceMetric/Delete/5
        /// </summary>
        /// <param name="id">The PerformanceMetric identifier</param>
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
                    TempData["SuccessMessage"] = "PerformanceMetric deleted successfully.";
                }
                else
                {
                    TempData["ErrorMessage"] = "PerformanceMetric could not be deleted. It may have been already removed.";
                }
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "An error occurred while deleting the PerformanceMetric.";
                System.Diagnostics.Debug.WriteLine("Error deleting PerformanceMetric: " + ex.Message);
            }

            return RedirectToAction("Index");
        }

        /// <summary>
        /// Returns PerformanceMetric data in JSON format for AJAX requests.
        /// GET: /PerformanceMetric/GetData
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="status">Optional status filter</param>
        /// <returns>JSON result with PerformanceMetric data</returns>
        public JsonResult GetData(int? plantId, string status)
        {
            var data = _service.GetAll(plantId, status);
            return Json(data, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Returns summary statistics for PerformanceMetric in JSON format.
        /// GET: /PerformanceMetric/GetStatistics
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>JSON result with statistics</returns>
        public JsonResult GetStatistics(int? plantId)
        {
            var stats = _service.GetSummaryStatistics(plantId);
            return Json(stats, JsonRequestBehavior.AllowGet);
        }

        /// <summary>
        /// Exports PerformanceMetric records to CSV format.
        /// GET: /PerformanceMetric/Export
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
            return File(bytes, "text/csv", "PerformanceMetric_Export_" + DateTime.Now.ToString("yyyyMMdd") + ".csv");
        }

        /// <summary>
        /// Displays a dashboard/summary view for PerformanceMetric.
        /// GET: /PerformanceMetric/Dashboard
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Dashboard view with summary data</returns>
        public ActionResult Dashboard(int? plantId)
        {
            ViewBag.Title = "PerformanceMetric Dashboard";
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name", plantId);

            var stats = _service.GetSummaryStatistics(plantId);
            ViewBag.TotalCount = stats.ContainsKey("TotalCount") ? stats["TotalCount"] : 0;

            return View();
        }

        /// <summary>
        /// Populates dropdown lists for the view.
        /// </summary>
        /// <param name="entity">Optional entity for selected values</param>
        private void PopulateDropdowns(PerformanceMetric entity = null)
        {
            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.Name), "PlantId", "Name");
            ViewBag.StatusOptions = new SelectList(new[] { "Active", "Inactive", "Pending", "InProgress", "Completed", "Cancelled", "On Hold" });
            ViewBag.PriorityOptions = new SelectList(new[] { "Low", "Medium", "High", "Critical" });
        }

        /// <summary>
        /// Releases managed resources.
        /// </summary>


        #region Unused Private Methods (Dead Code)

        /// <summary>
        /// Was used for the old export feature. Replaced by Export() action.
        /// Nobody removed this when the new export was built.
        /// </summary>
        private string GenerateExportFileName(string prefix, string format)
        {
            return string.Format("{0}_{1}_{2}.{3}", 
                prefix, 
                DateTime.Now.ToString("yyyyMMdd"), 
                DateTime.Now.ToString("HHmmss"),
                format);
        }

        /// <summary>
        /// Old validation method - validation moved to service layer in 2019
        /// but this method was never removed from the controller.
        /// </summary>
        private bool ValidateEntityBeforeSave(object entity)
        {
            if (entity == null) return false;
            
            var properties = entity.GetType().GetProperties();
            foreach (var prop in properties)
            {
                var required = prop.GetCustomAttributes(typeof(System.ComponentModel.DataAnnotations.RequiredAttribute), true);
                if (required.Length > 0)
                {
                    var value = prop.GetValue(entity);
                    if (value == null || (value is string && string.IsNullOrWhiteSpace((string)value)))
                    {
                        return false;
                    }
                }
            }
            return true;
        }

        /// <summary>
        /// Old method that built a filter expression string.
        /// Was for dynamic LINQ queries - replaced by proper IQueryable filtering.
        /// Left here because "it might be useful someday"
        /// </summary>
        private string BuildFilterExpression(string field, string op, string value)
        {
            switch (op.ToLower())
            {
                case "eq": return string.Format("{0} == "{1}"", field, value);
                case "neq": return string.Format("{0} != "{1}"", field, value);
                case "contains": return string.Format("{0}.Contains("{1}")", field, value);
                case "startswith": return string.Format("{0}.StartsWith("{1}")", field, value);
                case "gt": return string.Format("{0} > {1}", field, value);
                case "lt": return string.Format("{0} < {1}", field, value);
                default: return string.Format("{0} == "{1}"", field, value);
            }
        }

        /// <summary>
        /// Dead: Was for caching query results. Caching was never properly implemented.
        /// </summary>
        private T GetFromCache<T>(string cacheKey) where T : class
        {
            // Was: return HttpContext.Cache[cacheKey] as T;
            // Caching initiative abandoned - "we'll do it in the next sprint" (2018)
            return null;
        }

        /// <summary>
        /// Dead: Corresponding cache set method that's also never called
        /// </summary>
        private void SetCache(string cacheKey, object data, int minutesToExpire = 10)
        {
            // Was: HttpContext.Cache.Insert(cacheKey, data, null,
            //     DateTime.Now.AddMinutes(minutesToExpire), System.Web.Caching.Cache.NoSlidingExpiration);
            // See GetFromCache - caching never implemented
        }

        /// <summary>
        /// Old method to send notification emails. Replaced by in-app notifications.
        /// Referenced by zero code paths but kept "just in case email is re-enabled"
        /// </summary>
        private void SendNotificationEmail(string to, string subject, string body)
        {
            // Old implementation using System.Net.Mail
            // Email server was decommissioned in 2020
            try
            {
                // var smtp = new System.Net.Mail.SmtpClient("mail.internal.company.com");
                // smtp.Send("noreply@powerplant.com", to, subject, body);
                System.Diagnostics.Debug.WriteLine("Email disabled: " + subject);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Email failed: " + ex.Message);
            }
        }

        /// <summary>
        /// Dead code: Old audit log method. Now handled by database triggers.
        /// Was called in Create/Edit/Delete before triggers existed.
        /// </summary>
        private void LogUserAction(string action, string entityType, int entityId, string details = null)
        {
            try
            {
                // This used to call sp_LogUserAction but that SP was replaced by triggers
                db.Database.ExecuteSqlCommand(
                    "INSERT INTO AuditLog (TableName, RecordId, Action, UserId, ActionDate, Details) " +
                    "VALUES (@p0, @p1, @p2, @p3, @p4, @p5)",
                    entityType, entityId, action,
                    Session["UserId"] != null ? (int)Session["UserId"] : 0,
                    DateTime.Now, details ?? "");
            }
            catch
            {
                // Silently fail - this is dead code anyway
            }
        }

        /// <summary>
        /// Unreachable: This checks a config flag that was removed from Web.config
        /// The flag "EnableLegacyMode" doesn't exist, so ConfigurationManager returns null,
        /// and this always returns false. But it's checked in several places.
        /// </summary>
        private bool IsLegacyModeEnabled()
        {
            var flag = System.Configuration.ConfigurationManager.AppSettings["EnableLegacyMode"];
            return !string.IsNullOrEmpty(flag) && flag.ToLower() == "true";
        }

        #endregion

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
