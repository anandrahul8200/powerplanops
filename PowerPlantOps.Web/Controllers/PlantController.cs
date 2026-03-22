using System.Data.Entity;
using System.Linq;
using System.Net;
using PowerPlantOps.Web.Models;
using Microsoft.AspNetCore.Mvc;

using Microsoft.AspNetCore.Http;


namespace PowerPlantOps.Web.Controllers
{
    public class PlantController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();

        // GET: Plant
        public ActionResult Index()
        {
            var plants = db.Plants.OrderBy(p => p.PlantName).ToList();
            ViewBag.Title = "Power Plants";
            return View(plants);
        }

        // GET: Plant/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new StatusCodeResult(StatusCodes.Status400BadRequest);
            }

            // Eager load everything - not great for perf but it works
            var plant = db.Plants
                .Include(p => p.Equipment)
                .Include(p => p.GenerationLogs)
                .Include(p => p.EmissionsRecords)
                .FirstOrDefault(p => p.PlantId == id);

            if (plant == null)
            {
                return NotFound();
            }

            // Shove extra data into ViewBag because refactoring to ViewModel is "on the backlog"
            ViewBag.RecentGeneration = plant.GenerationLogs
                .OrderByDescending(g => g.Timestamp)
                .Take(48)
                .ToList();

            ViewBag.LatestEmissions = plant.EmissionsRecords
                .OrderByDescending(e => e.RecordDate)
                .FirstOrDefault();

            ViewBag.EquipmentCount = plant.Equipment.Count;
            ViewBag.RunningEquipment = plant.Equipment.Count(e => e.Status == "Running");

            ViewBag.Title = plant.PlantName;
            return View(plant);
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
