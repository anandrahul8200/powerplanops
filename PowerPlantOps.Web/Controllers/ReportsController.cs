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
