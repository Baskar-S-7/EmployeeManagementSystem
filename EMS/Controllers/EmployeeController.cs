using System;
using System.Collections.Generic;
using System.Web.Mvc;
using EmployeeManagement.Data;
using EmployeeManagement.Models;

namespace EmployeeManagement.Controllers
{
    public class EmployeeController : Controller
    {
        private readonly EmployeeRepository _repo;

        public EmployeeController()
        {
            _repo = new EmployeeRepository();
        }

        // ── INDEX — paged list with search/filter ─────────────────────────
        // GET: /Employee
        public ActionResult Index(EmployeeFilter filter)
        {
            try
            {
                var result = _repo.GetAll(filter);
                ViewBag.Departments = _repo.GetDepartments();
                ViewBag.Filter      = filter;
                return View(result);
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Failed to load employees. " + ex.Message;
                return View(new PagedResult<Employee> { Items = new List<Employee>() });
            }
        }

        // ── DETAILS — view single employee ────────────────────────────────
        // GET: /Employee/Details/5
        public ActionResult Details(int id)
        {
            try
            {
                Employee emp = _repo.GetById(id);
                if (emp == null)
                {
                    TempData["ErrorMessage"] = $"Employee with ID {id} not found.";
                    return RedirectToAction("Index");
                }
                return View(emp);
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Error loading employee details. " + ex.Message;
                return RedirectToAction("Index");
            }
        }

        // ── CREATE — show form ────────────────────────────────────────────
        // GET: /Employee/Create
        public ActionResult Create()
        {
            ViewBag.Departments = _repo.GetDepartments();
            return View(new Employee { DateOfJoining = DateTime.Today, IsActive = true });
        }

        // ── CREATE — save to DB ───────────────────────────────────────────
        // POST: /Employee/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(Employee emp)
        {
            // Custom email uniqueness validation
            if (_repo.EmailExists(emp.Email))
                ModelState.AddModelError("Email", "This email is already registered.");

            if (!ModelState.IsValid)
            {
                ViewBag.Departments = _repo.GetDepartments();
                return View(emp);
            }

            try
            {
                int newId = _repo.Insert(emp);
                TempData["SuccessMessage"] = $"Employee '{emp.FirstName} {emp.LastName}' added successfully. (ID: {newId})";
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Failed to save employee. " + ex.Message);
                ViewBag.Departments = _repo.GetDepartments();
                return View(emp);
            }
        }

        // ── EDIT — load form ──────────────────────────────────────────────
        // GET: /Employee/Edit/5
        public ActionResult Edit(int id)
        {
            try
            {
                Employee emp = _repo.GetById(id);
                if (emp == null)
                {
                    TempData["ErrorMessage"] = $"Employee with ID {id} not found.";
                    return RedirectToAction("Index");
                }
                ViewBag.Departments = _repo.GetDepartments();
                return View(emp);
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Error loading employee. " + ex.Message;
                return RedirectToAction("Index");
            }
        }

        // ── EDIT — save changes ───────────────────────────────────────────
        // POST: /Employee/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(Employee emp)
        {
            // Exclude current employee when checking email uniqueness
            if (_repo.EmailExists(emp.Email, emp.EmployeeId))
                ModelState.AddModelError("Email", "This email is already used by another employee.");

            if (!ModelState.IsValid)
            {
                ViewBag.Departments = _repo.GetDepartments();
                return View(emp);
            }

            try
            {
                bool updated = _repo.Update(emp);
                if (updated)
                    TempData["SuccessMessage"] = $"Employee '{emp.FirstName} {emp.LastName}' updated successfully.";
                else
                    TempData["ErrorMessage"] = "No changes were saved. Please try again.";

                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Failed to update employee. " + ex.Message);
                ViewBag.Departments = _repo.GetDepartments();
                return View(emp);
            }
        }

        // ── DELETE — confirm page ─────────────────────────────────────────
        // GET: /Employee/Delete/5
        public ActionResult Delete(int id)
        {
            try
            {
                Employee emp = _repo.GetById(id);
                if (emp == null)
                {
                    TempData["ErrorMessage"] = $"Employee with ID {id} not found.";
                    return RedirectToAction("Index");
                }
                return View(emp);
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Error loading employee. " + ex.Message;
                return RedirectToAction("Index");
            }
        }

        // ── DELETE — execute soft delete ──────────────────────────────────
        // POST: /Employee/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                Employee emp = _repo.GetById(id);
                bool deleted = _repo.Delete(id);

                if (deleted)
                    TempData["SuccessMessage"] = $"Employee '{emp?.FirstName} {emp?.LastName}' has been deactivated.";
                else
                    TempData["ErrorMessage"] = "Delete failed. Employee may not exist.";
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Error deleting employee. " + ex.Message;
            }

            return RedirectToAction("Index");
        }
    }
}
