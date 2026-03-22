using System;
using System.Data.Entity;
using System.Linq;
using System.Net;
using PowerPlantOps.Web.Models;
using Microsoft.AspNetCore.Mvc;

using Microsoft.AspNetCore.Mvc.Rendering;

using Microsoft.AspNetCore.Mvc.ModelBinding;


namespace PowerPlantOps.Web.Controllers
{
    public class MaintenanceController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();

        // GET: Maintenance
        public ActionResult Index(string status)
        {
            var query = db.MaintenanceOrders
                .Include(m => m.Equipment)
                .Include(m => m.Equipment.Plant)
                .AsQueryable();

            if (!string.IsNullOrEmpty(status))
            {
                query = query.Where(m => m.Status == status);
                ViewBag.CurrentFilter = status;
            }

            var orders = query.OrderByDescending(m => m.CreatedDate).ToList();

            // Summary counts for the filter badges
            ViewBag.OpenCount = db.MaintenanceOrders.Count(m => m.Status == "Open");
            ViewBag.InProgressCount = db.MaintenanceOrders.Count(m => m.Status == "InProgress");
            ViewBag.CompletedCount = db.MaintenanceOrders.Count(m => m.Status == "Completed");

            ViewBag.Title = "Maintenance Orders";
            return View(orders);
        }

        // GET: Maintenance/Create
        public ActionResult Create()
        {
            ViewBag.EquipmentId = new SelectList(
                db.Equipment.Include(e => e.Plant)
                    .OrderBy(e => e.Plant.PlantName)
                    .Select(e => new { e.EquipmentId, DisplayName = e.Plant.PlantName + " - " + e.EquipmentName }),
                "EquipmentId", "DisplayName");

            ViewBag.Title = "New Work Order";
            return View();
        }

        // POST: Maintenance/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(MaintenanceOrder order)
        {
            if (ModelState.IsValid)
            {
                // Auto-generate work order number - legacy style
                order.WorkOrderNumber = "WO-" + DateTime.Now.ToString("yyyyMMdd") + "-" + new Random().Next(1000, 9999);
                order.CreatedDate = DateTime.Now;
                order.Status = "Open";

                db.MaintenanceOrders.Add(order);
                db.SaveChanges();

                // Store success message in TempData - old school flash messages
                TempData["SuccessMessage"] = "Work order " + order.WorkOrderNumber + " created successfully.";
                return RedirectToAction("Index");
            }

            ViewBag.EquipmentId = new SelectList(
                db.Equipment.Include(e => e.Plant)
                    .OrderBy(e => e.Plant.PlantName)
                    .Select(e => new { e.EquipmentId, DisplayName = e.Plant.PlantName + " - " + e.EquipmentName }),
                "EquipmentId", "DisplayName");

            return View(order);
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
