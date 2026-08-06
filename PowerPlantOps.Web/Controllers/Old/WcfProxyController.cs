using System;
using System.Web.Mvc;

namespace PowerPlantOps.Web.Controllers.Old
{
    /// <summary>
    /// DEPRECATED: WCF Service proxy controller.
    /// 
    /// This was used in 2014-2017 when we had a WCF service layer between
    /// the web app and the database. The WCF services were removed in the
    /// 2017 "simplification" project and replaced with direct EF access.
    /// 
    /// No routes point here anymore. Completely dead code.
    /// The WCF service references were removed from the project but this
    /// controller was accidentally left behind.
    /// 
    /// TODO: Delete this file (it's been "TODO" since 2017)
    /// </summary>
    [Obsolete("WCF services removed in 2017. This controller is dead code.")]
    public class WcfProxyController : Controller
    {
        // OLD: WCF service endpoint configuration
        // These services no longer exist
        // private readonly string _plantServiceUrl = "http://internal-wcf:8080/PlantService.svc";
        // private readonly string _maintenanceServiceUrl = "http://internal-wcf:8080/MaintenanceService.svc";
        // private readonly string _reportingServiceUrl = "http://internal-wcf:8080/ReportingService.svc";

        public ActionResult GetPlantData(int id)
        {
            // Old WCF call:
            // using (var client = new PlantServiceClient())
            // {
            //     var data = client.GetPlantById(id);
            //     return Json(data, JsonRequestBehavior.AllowGet);
            // }
            
            return new HttpStatusCodeResult(410, "This endpoint has been removed. Use /Plant/Details/" + id);
        }

        public ActionResult GetEquipmentStatus(int plantId)
        {
            // Was: var client = new EquipmentServiceClient();
            // var data = client.GetEquipmentByPlant(plantId);
            return new HttpStatusCodeResult(410, "Use /Equipment?plantId=" + plantId);
        }

        public ActionResult SubmitMaintenanceRequest(FormCollection form)
        {
            // This entire action is unreachable - no form submits here
            return new HttpStatusCodeResult(410, "Use /Maintenance/Create");
        }

        /// <summary>
        /// This was an old SOAP endpoint wrapper. Completely dead.
        /// </summary>
        [HttpPost]
        public ActionResult ProcessWorkOrder(string xmlPayload)
        {
            // Was parsing SOAP XML from a third-party system
            // That system was replaced in 2016
            return new HttpStatusCodeResult(410, "SOAP integration removed.");
        }
    }
}
