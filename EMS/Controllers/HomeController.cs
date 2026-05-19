using System;
using System.Web.Mvc;
using EmployeeManagement.Data;

namespace EmployeeManagement.Controllers
{
    public class HomeController : Controller
    {
        private readonly EmployeeRepository _repo;

        public HomeController()
        {
            _repo = new EmployeeRepository();
        }

        // GET: /Home  or  /
        public ActionResult Index()
        {
            try
            {
                var stats = _repo.GetDashboardStats();
                return View(stats);
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Dashboard error: " + ex.Message;
                return View(null);
            }
        }
    }
}
