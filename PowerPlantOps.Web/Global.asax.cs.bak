using System;
using System.Web;
using System.Web.Mvc;
using System.Web.Optimization;
using System.Web.Routing;

namespace PowerPlantOps.Web
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            AreaRegistration.RegisterAllAreas();
            FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);

            // Log app start - added after that time the app pool kept recycling
            System.Diagnostics.Debug.WriteLine("PowerPlant Ops Dashboard started at " + DateTime.Now);
        }

        protected void Application_Error(object sender, EventArgs e)
        {
            // Global error handler - just log it and show generic error page
            // TODO: Add proper logging (NLog? Log4Net?) - backlog item since 2016
            var exception = Server.GetLastError();
            System.Diagnostics.Debug.WriteLine("Unhandled error: " + exception?.Message);
        }

        protected void Session_Start(object sender, EventArgs e)
        {
            // Session timeout set to 30 min in web.config
            // Operators complained about getting logged out during shift changes
            Session.Timeout = 30;
        }
    }
}
