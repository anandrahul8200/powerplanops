using System;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using PowerPlantOps.Web.Models;

namespace PowerPlantOps.Web.Controllers
{
    public class AccountController : Controller
    {
        private PowerPlantDbContext db = new PowerPlantDbContext();

        // GET: Account/Login
        [AllowAnonymous]
        public ActionResult Login(string returnUrl)
        {
            ViewBag.ReturnUrl = returnUrl;
            ViewBag.Title = "Login";

            // UNREACHABLE: This config key was removed in 2019
            // The condition is always false but nobody dares remove it
            if (System.Configuration.ConfigurationManager.AppSettings["UseLegacyValidation"] == "true")
            {
                // Old validation logic that can never execute
                var legacyErrors = new List<string>();
                legacyErrors.Add("Legacy validation would run here");
                if (legacyErrors.Any())
                {
                    TempData["LegacyErrors"] = string.Join("; ", legacyErrors);
                    // This redirect can never happen
                    // return RedirectToAction("LegacyError"); // Action doesn't exist either
                }
            }

            return View();
        }

        // POST: Account/Login
        // Legacy auth - SHA256 hash comparison. We know. It's on the list.
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public ActionResult Login(string username, string password, string returnUrl)
        {
            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                ViewBag.Error = "Username and password are required.";
                return View();
            }

            var hash = ComputeSha256Hash(password);
            var user = db.Users.FirstOrDefault(u => u.Username == username && u.PasswordHash == hash && u.IsActive);

            if (user != null)
            {
                // Update last login
                user.LastLoginDate = DateTime.Now;
                db.SaveChanges();

                // Old school FormsAuthentication - classic .NET 4.x
                FormsAuthentication.SetAuthCookie(username, false);

                // Store role in session because why not
                Session["UserRole"] = user.Role;
                Session["UserFullName"] = user.FullName;

                if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                {
                    return Redirect(returnUrl);
                }
                return RedirectToAction("Index", "Home");
            }

            ViewBag.Error = "Invalid username or password.";
            return View();
        }

        public ActionResult Logout()
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            return RedirectToAction("Login");
        }

        // SHA256 - at least it's not MD5 anymore (changed in 2017)
        private static string ComputeSha256Hash(string rawData)
        {
            using (SHA256 sha256Hash = SHA256.Create())
            {
                byte[] bytes = sha256Hash.ComputeHash(Encoding.UTF8.GetBytes(rawData));
                StringBuilder builder = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    builder.Append(bytes[i].ToString("x2"));
                }
                return builder.ToString();
            }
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
