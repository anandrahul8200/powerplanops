using System;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using PowerPlantOps.Web.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Threading.Tasks;
using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Http;


namespace PowerPlantOps.Web.Controllers
{
public class AccountController : Controller
{
    private readonly IHttpContextAccessor _httpContextAccessor;
    private PowerPlantDbContext db;

    public AccountController(IHttpContextAccessor httpContextAccessor)
    {
        _httpContextAccessor = httpContextAccessor;
        db = new PowerPlantDbContext();
    }

        // GET: Account/Login
        [AllowAnonymous]
        public ActionResult Login(string returnUrl)
        {
            ViewBag.ReturnUrl = returnUrl;
            ViewBag.Title = "Login";
            return View();
        }

        // POST: Account/Login
        // Legacy auth - SHA256 hash comparison. We know. It's on the list.
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> Login(string username, string password, string returnUrl)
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

                var claims = new[] { new Claim(ClaimTypes.Name, username) };
                var identity = new ClaimsIdentity(claims, "Cookie");
                var principal = new ClaimsPrincipal(identity);
                await HttpContext.SignInAsync(principal);

                // Store role in session because why not
                _httpContextAccessor.HttpContext.Session.SetString("UserRole", user.Role);
                _httpContextAccessor.HttpContext.Session.SetString("UserFullName", user.FullName);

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
            HttpContext.SignOutAsync().GetAwaiter().GetResult();
            _httpContextAccessor.HttpContext.Session.Clear();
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
