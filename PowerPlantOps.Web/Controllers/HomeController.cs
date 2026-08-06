using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Mvc;
using PowerPlantOps.Web.Models;

namespace PowerPlantOps.Web.Controllers
{
    public class HomeController : Controller
    {
        // No DI - just new it up. Works fine. - Original dev, 2013
        private PowerPlantDbContext db = new PowerPlantDbContext();

        public ActionResult Index()
        {
            // Store user preference in session - legacy pattern
            if (Session["LastVisited"] == null)
            {
                Session["LastVisited"] = DateTime.Now;
            }

            // Dashboard summary data via ViewBag (should be a ViewModel but whatever)
            ViewBag.TotalPlants = db.Plants.Count();
            ViewBag.OnlinePlants = db.Plants.Count(p => p.Status == "Online");
            ViewBag.TotalEquipment = db.Equipment.Count();
            ViewBag.CriticalEquipment = db.Equipment.Count(e => e.Status == "Critical");
            ViewBag.OpenWorkOrders = db.MaintenanceOrders.Count(m => m.Status == "Open" || m.Status == "InProgress");
            ViewBag.OverdueOrders = db.MaintenanceOrders.Count(m => m.DueDate < DateTime.Now && m.Status != "Completed" && m.Status != "Cancelled");

            // Get total generation for today using stored proc
            // Yeah we call stored procs directly from controllers. Sue us.
            try
            {
                var todayOutput = db.Database.SqlQuery<decimal>(
                    "EXEC sp_GetTotalDailyOutput @Date",
                    new SqlParameter("@Date", DateTime.Today)
                ).FirstOrDefault();
                ViewBag.TodayOutputMW = todayOutput;
            }
            catch
            {
                ViewBag.TodayOutputMW = 0m;
            }

            // Recent generation data for chart (last 24 hours)
            var yesterday = DateTime.Now.AddHours(-24);
            ViewBag.RecentGeneration = db.GenerationLogs
                .Where(g => g.Timestamp >= yesterday)
                .OrderBy(g => g.Timestamp)
                .Select(g => new { g.Timestamp, g.OutputMW })
                .ToList();

            // Recent alerts - equipment with issues
            ViewBag.Alerts = db.Equipment
                .Where(e => e.Status == "Critical" || e.Status == "Warning")
                .Include(e => e.Plant)
                .OrderByDescending(e => e.Status == "Critical")
                .Take(5)
                .ToList();

            ViewBag.Title = "Dashboard";
            return View();
        }

        // AJAX endpoint for real-time chart data
        // Added by intern in summer 2019
        [HttpGet]
        public JsonResult GetGenerationData(int hours = 24)
        {
            var since = DateTime.Now.AddHours(-hours);
            var data = db.GenerationLogs
                .Where(g => g.Timestamp >= since)
                .GroupBy(g => DbFunctions.TruncateTime(g.Timestamp))
                .Select(grp => new
                {
                    Date = grp.Key,
                    TotalMW = grp.Sum(g => g.OutputMW),
                    AvgEfficiency = grp.Average(g => g.Efficiency)
                })
                .OrderBy(x => x.Date)
                .ToList();

            return Json(data, JsonRequestBehavior.AllowGet);
        }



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
            }
            base.Dispose(disposing);
        }
    }
}
