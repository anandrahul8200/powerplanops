using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.Mvc;
using Microsoft.Reporting.WebForms;
using PowerPlantOps.Web.Models;

namespace PowerPlantOps.Web.Controllers
{
    /// <summary>
    /// Reports controller - uses SSRS ReportViewer for rendering .rdlc reports
    /// This was set up by the BI team back in 2015
    /// DO NOT TOUCH unless you know what you're doing with ReportViewer - it's fragile
    /// </summary>
    public class ReportsController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();

        // GET: Reports
        public ActionResult Index()
        {
            ViewBag.Title = "Reports";
            return View();
        }

        // GET: Reports/DailyGeneration
        public ActionResult DailyGeneration(DateTime? reportDate)
        {
            var date = reportDate ?? DateTime.Today;
            ViewBag.ReportDate = date;
            ViewBag.Title = "Daily Generation Report";

            // Build the SSRS local report
            var report = new LocalReport();
            report.ReportPath = Server.MapPath("~/Reports/DailyGeneration.rdlc");

            // Get data from stored procedure
            var connStr = ConfigurationManager.ConnectionStrings["PowerPlantOpsDb"].ConnectionString;
            var dt = new DataTable();

            using (var conn = new SqlConnection(connStr))
            {
                var cmd = new SqlCommand("sp_GetDailyGenerationReport", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReportDate", date);

                conn.Open();
                var adapter = new SqlDataAdapter(cmd);
                adapter.Fill(dt);
            }

            // Set report data source
            var dataSource = new ReportDataSource("DailyGenerationData", dt);
            report.DataSources.Add(dataSource);

            // Add report parameters
            report.SetParameters(new ReportParameter("ReportDate", date.ToString("yyyy-MM-dd")));
            report.SetParameters(new ReportParameter("CompanyName", "PowerGrid Energy Corp"));

            ViewBag.Report = report;
            return View();
        }

        // GET: Reports/EmissionsCompliance
        public ActionResult EmissionsCompliance(int? month, int? year)
        {
            var reportMonth = month ?? DateTime.Now.Month;
            var reportYear = year ?? DateTime.Now.Year;

            ViewBag.ReportMonth = reportMonth;
            ViewBag.ReportYear = reportYear;
            ViewBag.Title = "Emissions Compliance Report";

            // Build the SSRS local report
            var report = new LocalReport();
            report.ReportPath = Server.MapPath("~/Reports/EmissionsCompliance.rdlc");

            // Get data from stored procedure
            var connStr = ConfigurationManager.ConnectionStrings["PowerPlantOpsDb"].ConnectionString;
            var dt = new DataTable();

            using (var conn = new SqlConnection(connStr))
            {
                var cmd = new SqlCommand("sp_GetEmissionsComplianceReport", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@Month", reportMonth);
                cmd.Parameters.AddWithValue("@Year", reportYear);

                conn.Open();
                var adapter = new SqlDataAdapter(cmd);
                adapter.Fill(dt);
            }

            var dataSource = new ReportDataSource("EmissionsData", dt);
            report.DataSources.Add(dataSource);

            report.SetParameters(new ReportParameter("ReportMonth", reportMonth.ToString()));
            report.SetParameters(new ReportParameter("ReportYear", reportYear.ToString()));

            ViewBag.Report = report;
            return View();
        }

        // Export report to PDF - used by the managers who love their printed reports
        [HttpGet]
        public ActionResult ExportToPdf(string reportName, string date)
        {
            var report = new LocalReport();
            report.ReportPath = Server.MapPath("~/Reports/" + reportName + ".rdlc");

            var connStr = ConfigurationManager.ConnectionStrings["PowerPlantOpsDb"].ConnectionString;
            var dt = new DataTable();

            using (var conn = new SqlConnection(connStr))
            {
                var cmd = new SqlCommand("sp_GetDailyGenerationReport", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReportDate", DateTime.Parse(date));

                conn.Open();
                var adapter = new SqlDataAdapter(cmd);
                adapter.Fill(dt);
            }

            report.DataSources.Add(new ReportDataSource("DailyGenerationData", dt));

            // Render as PDF
            string mimeType, encoding, fileNameExtension;
            string[] streams;
            Warning[] warnings;

            var renderedBytes = report.Render("PDF", null, out mimeType, out encoding, out fileNameExtension, out streams, out warnings);

            return File(renderedBytes, mimeType, reportName + "_" + date + ".pdf");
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
