using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using PowerPlantOps.Web.Models;
using Microsoft.Data.SqlClient;

using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;


namespace PowerPlantOps.Web.Controllers
{
    public class HomeController : Controller
    {
        private readonly IHttpContextAccessor _httpContextAccessor;
        private PowerPlantDbContext db = new PowerPlantDbContext();

        public HomeController(IHttpContextAccessor httpContextAccessor)
        {
            _httpContextAccessor = httpContextAccessor;
        }

        public ActionResult Index()
        {
            // Store user preference in session - legacy pattern
            if (!_httpContextAccessor.HttpContext.Session.TryGetValue("LastVisited", out var _))
            {
                _httpContextAccessor.HttpContext.Session.SetString("LastVisited", DateTime.Now.ToString());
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

            return Json(data);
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
