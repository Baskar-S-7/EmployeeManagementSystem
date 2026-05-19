namespace EmployeeManagement.Models
{
    public class EmployeeFilter
    {
        public string SearchTerm { get; set; }
        public string Department { get; set; }
        public bool? IsActive { get; set; }
        public int PageNumber { get; set; } = 1;
        public int PageSize { get; set; } = 10;
    }

    public class PagedResult<T>
    {
        public System.Collections.Generic.List<T> Items { get; set; }
        public int TotalCount { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int TotalPages => (int)System.Math.Ceiling((double)TotalCount / PageSize);
        public bool HasPrevious => PageNumber > 1;
        public bool HasNext => PageNumber < TotalPages;
    }

    public class DashboardStats
    {
        public int TotalEmployees { get; set; }
        public int ActiveEmployees { get; set; }
        public int InactiveEmployees { get; set; }
        public int NewJoineesThisMonth { get; set; }
        public decimal AverageSalary { get; set; }
        public System.Collections.Generic.List<DepartmentStat> DepartmentWise { get; set; }
    }

    public class DepartmentStat
    {
        public string Department { get; set; }
        public int Count { get; set; }
    }
}
