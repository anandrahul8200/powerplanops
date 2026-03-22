using System.Data.Entity;
using System.Linq;
using System.Net;
using PowerPlantOps.Web.Models;
using Microsoft.AspNetCore.Mvc;

using Microsoft.AspNetCore.Mvc.Rendering;

using Microsoft.AspNetCore.Http;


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
                return new StatusCodeResult(StatusCodes.Status400BadRequest);
            }

            var equipment = db.Equipment
                .Include(e => e.Plant)
                .Include(e => e.MaintenanceOrders)
                .FirstOrDefault(e => e.EquipmentId == id);

            if (equipment == null)
            {
                return NotFound();
            }

            // Recent maintenance history
            ViewBag.RecentMaintenance = equipment.MaintenanceOrders
                .OrderByDescending(m => m.CreatedDate)
                .Take(10)
                .ToList();

            ViewBag.Title = equipment.EquipmentName;
            return View(equipment);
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
