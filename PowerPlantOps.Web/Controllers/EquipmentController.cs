using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using PowerPlantOps.Web.Models;

namespace PowerPlantOps.Web.Controllers
{
    public class EquipmentController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();

        // GET: Equipment
        public ActionResult Index(string status, int? plantId)
        {
            var query = db.Equipment.Include(e => e.Plant).AsQueryable();

            // Filter by status if provided
            if (!string.IsNullOrEmpty(status))
            {
                query = query.Where(e => e.Status == status);
                ViewBag.CurrentFilter = status;
            }

            // Filter by plant if provided
            if (plantId.HasValue)
            {
                query = query.Where(e => e.PlantId == plantId.Value);
                ViewBag.CurrentPlant = plantId.Value;
            }

            ViewBag.Plants = new SelectList(db.Plants.OrderBy(p => p.PlantName), "PlantId", "PlantName", plantId);
            ViewBag.Title = "Equipment";

            var equipment = query.OrderBy(e => e.Plant.PlantName).ThenBy(e => e.EquipmentName).ToList();
            return View(equipment);
        }

        // GET: Equipment/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }

            var equipment = db.Equipment
                .Include(e => e.Plant)
                .Include(e => e.MaintenanceOrders)
                .FirstOrDefault(e => e.EquipmentId == id);

            if (equipment == null)
            {
                return HttpNotFound();
            }

            // Recent maintenance history
            ViewBag.RecentMaintenance = equipment.MaintenanceOrders
                .OrderByDescending(m => m.CreatedDate)
                .Take(10)
                .ToList();

            ViewBag.Title = equipment.EquipmentName;
            return View(equipment);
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
