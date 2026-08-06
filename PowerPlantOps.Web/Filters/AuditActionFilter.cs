using System;
using System.Diagnostics;
using System.Web.Mvc;

namespace PowerPlantOps.Web.Filters
{
    /// <summary>
    /// Action filter that logs controller action execution for auditing purposes.
    /// Captures request details, execution time, and any errors.
    /// </summary>
    public class AuditActionFilter : ActionFilterAttribute
    {
        private Stopwatch _stopwatch;

        /// <summary>
        /// Called before the action method executes.
        /// </summary>
        public override void OnActionExecuting(ActionExecutingContext filterContext)
        {
            _stopwatch = Stopwatch.StartNew();

            var controller = filterContext.ActionDescriptor.ControllerDescriptor.ControllerName;
            var action = filterContext.ActionDescriptor.ActionName;
            var user = filterContext.HttpContext.User?.Identity?.Name ?? "Anonymous";
            var ipAddress = filterContext.HttpContext.Request.UserHostAddress;

            Debug.WriteLine(string.Format(
                "[AUDIT] {0} - User: {1} | Action: {2}/{3} | IP: {4}",
                DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                user, controller, action, ipAddress));

            base.OnActionExecuting(filterContext);
        }

        /// <summary>
        /// Called after the action method executes.
        /// </summary>
        public override void OnActionExecuted(ActionExecutedContext filterContext)
        {
            _stopwatch.Stop();

            var controller = filterContext.ActionDescriptor.ControllerDescriptor.ControllerName;
            var action = filterContext.ActionDescriptor.ActionName;
            var executionTime = _stopwatch.ElapsedMilliseconds;

            if (filterContext.Exception != null)
            {
                Debug.WriteLine(string.Format(
                    "[AUDIT-ERROR] {0}/{1} | Duration: {2}ms | Error: {3}",
                    controller, action, executionTime, filterContext.Exception.Message));
            }
            else
            {
                Debug.WriteLine(string.Format(
                    "[AUDIT] {0}/{1} completed | Duration: {2}ms",
                    controller, action, executionTime));
            }

            base.OnActionExecuted(filterContext);
        }
    }

    /// <summary>
    /// Exception filter that logs unhandled exceptions.
    /// </summary>
    public class GlobalExceptionFilter : IExceptionFilter
    {
        public void OnException(ExceptionContext filterContext)
        {
            var controller = filterContext.RouteData.Values["controller"]?.ToString();
            var action = filterContext.RouteData.Values["action"]?.ToString();

            Debug.WriteLine(string.Format(
                "[EXCEPTION] {0} - {1}/{2}: {3}\nStack: {4}",
                DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                controller, action,
                filterContext.Exception.Message,
                filterContext.Exception.StackTrace));
        }
    }

    /// <summary>
    /// Action filter to check and enforce session timeout.
    /// </summary>
    public class SessionTimeoutFilter : ActionFilterAttribute
    {
        public override void OnActionExecuting(ActionExecutingContext filterContext)
        {
            var session = filterContext.HttpContext.Session;
            if (session != null && session.IsNewSession)
            {
                var cookie = filterContext.HttpContext.Request.Headers["Cookie"];
                if (!string.IsNullOrEmpty(cookie) && cookie.IndexOf("ASP.NET_SessionId", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    // Session has timed out
                    filterContext.Result = new RedirectResult("~/Account/Login?timeout=true");
                    return;
                }
            }
            base.OnActionExecuting(filterContext);
        }
    }
}
