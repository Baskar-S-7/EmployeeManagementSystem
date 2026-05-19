using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using EmployeeManagement.Models;

namespace EmployeeManagement.Data
{
    /// <summary>
    /// Repository pattern: all employee DB operations isolated here.
    /// Controllers call this — never touch SQL directly.
    /// </summary>
    public class EmployeeRepository
    {
        private readonly DatabaseHelper _db;

        public EmployeeRepository()
        {
            _db = new DatabaseHelper();
        }

        // ── Map DataRow → Employee object ─────────────────────────────────
        private Employee MapRow(DataRow row)
        {
            return new Employee
            {
                EmployeeId   = Convert.ToInt32(row["EmployeeId"]),
                EmployeeCode = row["EmployeeCode"].ToString(),
                FirstName    = row["FirstName"].ToString(),
                LastName     = row["LastName"].ToString(),
                Email        = row["Email"].ToString(),
                PhoneNumber  = row["PhoneNumber"].ToString(),
                Department   = row["Department"].ToString(),
                Designation  = row["Designation"].ToString(),
                DateOfJoining= Convert.ToDateTime(row["DateOfJoining"]),
                Salary       = Convert.ToDecimal(row["Salary"]),
                IsActive     = Convert.ToBoolean(row["IsActive"]),
                Remarks      = row["Remarks"] == DBNull.Value ? null : row["Remarks"].ToString(),
                CreatedOn    = Convert.ToDateTime(row["CreatedOn"]),
                ModifiedOn   = row["ModifiedOn"] == DBNull.Value
                                 ? (DateTime?)null
                                 : Convert.ToDateTime(row["ModifiedOn"])
            };
        }

        // ── Get paged list with optional filters ──────────────────────────
        public PagedResult<Employee> GetAll(EmployeeFilter filter)
        {
            var parameters = new[]
            {
                new SqlParameter("@SearchTerm",  (object)filter.SearchTerm  ?? DBNull.Value),
                new SqlParameter("@Department",  (object)filter.Department  ?? DBNull.Value),
                new SqlParameter("@IsActive",    (object)filter.IsActive    ?? DBNull.Value),
                new SqlParameter("@PageNumber",  filter.PageNumber),
                new SqlParameter("@PageSize",    filter.PageSize)
            };

            // SP returns 2 result sets: data rows + total count
            DataSet ds = _db.ExecuteDataSet("usp_Employee_GetAll", parameters);

            var result = new PagedResult<Employee>
            {
                Items      = new List<Employee>(),
                PageNumber = filter.PageNumber,
                PageSize   = filter.PageSize
            };

            if (ds.Tables.Count > 0)
                foreach (DataRow row in ds.Tables[0].Rows)
                    result.Items.Add(MapRow(row));

            if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
                result.TotalCount = Convert.ToInt32(ds.Tables[1].Rows[0][0]);

            return result;
        }

        // ── Get single employee by ID ──────────────────────────────────────
        public Employee GetById(int id)
        {
            var parameters = new[] { new SqlParameter("@EmployeeId", id) };
            DataTable dt = _db.ExecuteDataTable("usp_Employee_GetById", parameters);

            if (dt.Rows.Count == 0)
                return null;

            return MapRow(dt.Rows[0]);
        }

        // ── Insert new employee, return generated ID ───────────────────────
        public int Insert(Employee emp)
        {
            var parameters = new[]
            {
                new SqlParameter("@EmployeeCode", emp.EmployeeCode),
                new SqlParameter("@FirstName",    emp.FirstName),
                new SqlParameter("@LastName",     emp.LastName),
                new SqlParameter("@Email",        emp.Email),
                new SqlParameter("@PhoneNumber",  emp.PhoneNumber),
                new SqlParameter("@Department",   emp.Department),
                new SqlParameter("@Designation",  emp.Designation),
                new SqlParameter("@DateOfJoining",emp.DateOfJoining),
                new SqlParameter("@Salary",       emp.Salary),
                new SqlParameter("@IsActive",     emp.IsActive),
                new SqlParameter("@Remarks",      (object)emp.Remarks ?? DBNull.Value)
            };

            object result = _db.ExecuteScalar("usp_Employee_Insert", parameters);
            return Convert.ToInt32(result);
        }

        // ── Update existing employee ───────────────────────────────────────
        public bool Update(Employee emp)
        {
            var parameters = new[]
            {
                new SqlParameter("@EmployeeId",   emp.EmployeeId),
                new SqlParameter("@EmployeeCode", emp.EmployeeCode),
                new SqlParameter("@FirstName",    emp.FirstName),
                new SqlParameter("@LastName",     emp.LastName),
                new SqlParameter("@Email",        emp.Email),
                new SqlParameter("@PhoneNumber",  emp.PhoneNumber),
                new SqlParameter("@Department",   emp.Department),
                new SqlParameter("@Designation",  emp.Designation),
                new SqlParameter("@DateOfJoining",emp.DateOfJoining),
                new SqlParameter("@Salary",       emp.Salary),
                new SqlParameter("@IsActive",     emp.IsActive),
                new SqlParameter("@Remarks",      (object)emp.Remarks ?? DBNull.Value)
            };

            int rows = _db.ExecuteNonQuery("usp_Employee_Update", parameters);
            return rows > 0;
        }

        // ── Soft delete (sets IsActive = false) ───────────────────────────
        public bool Delete(int id)
        {
            var parameters = new[] { new SqlParameter("@EmployeeId", id) };
            int rows = _db.ExecuteNonQuery("usp_Employee_Delete", parameters);
            return rows > 0;
        }

        // ── Check if email already exists (exclude current employee on edit)
        public bool EmailExists(string email, int excludeId = 0)
        {
            var parameters = new[]
            {
                new SqlParameter("@Email",      email),
                new SqlParameter("@ExcludeId",  excludeId)
            };
            object result = _db.ExecuteScalar("usp_Employee_EmailExists", parameters);
            return Convert.ToInt32(result) > 0;
        }

        // ── Dashboard statistics ───────────────────────────────────────────
        public DashboardStats GetDashboardStats()
        {
            DataSet ds = _db.ExecuteDataSet("usp_Employee_DashboardStats");
            var stats = new DashboardStats
            {
                DepartmentWise = new List<DepartmentStat>()
            };

            // Table 0: summary row
            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
            {
                DataRow r = ds.Tables[0].Rows[0];
                stats.TotalEmployees       = Convert.ToInt32(r["TotalEmployees"]);
                stats.ActiveEmployees      = Convert.ToInt32(r["ActiveEmployees"]);
                stats.InactiveEmployees    = Convert.ToInt32(r["InactiveEmployees"]);
                stats.NewJoineesThisMonth  = Convert.ToInt32(r["NewJoineesThisMonth"]);
                stats.AverageSalary        = Convert.ToDecimal(r["AverageSalary"]);
            }

            // Table 1: department breakdown
            if (ds.Tables.Count > 1)
                foreach (DataRow row in ds.Tables[1].Rows)
                    stats.DepartmentWise.Add(new DepartmentStat
                    {
                        Department = row["Department"].ToString(),
                        Count      = Convert.ToInt32(row["EmpCount"])
                    });

            return stats;
        }

        // ── List of departments (for dropdown) ────────────────────────────
        public List<string> GetDepartments()
        {
            DataTable dt = _db.ExecuteDataTable("usp_Department_GetAll");
            var list = new List<string>();
            foreach (DataRow row in dt.Rows)
                list.Add(row["DepartmentName"].ToString());
            return list;
        }
    }
}
