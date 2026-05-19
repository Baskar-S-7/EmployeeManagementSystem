# Employee Management System (EMS)

A full-stack **ASP.NET MVC** web application for managing employee records in an organisation.  
Built with **C#**, **ASP.NET MVC 5**, **ADO.NET**, and **SQL Server**.

---

## Features

- **Dashboard** — live stats: total, active, inactive employees, new joiners this month, average salary, department-wise headcount
- **Employee List** — searchable, filterable (by department & status), paginated table
- **Add Employee** — form with full server-side + client-side validation
- **Edit Employee** — pre-filled form, duplicate email check
- **View Details** — complete employee profile
- **Soft Delete** — deactivates employee record (data retained for audit)
- **Audit Log** — every insert/update/delete auto-logged in DB
- **Repository Pattern** — clean separation of data access from business logic
- **Stored Procedures** — all DB operations through SQL Server stored procedures

---

## Tech Stack

| Layer      | Technology                         |
|------------|------------------------------------|
| Frontend   | ASP.NET MVC 5 Razor Views, Bootstrap 4 |
| Backend    | C# .NET Framework 4.7.2            |
| Database   | SQL Server (ADO.NET + Stored Procedures) |
| ORM        | None — raw ADO.NET with DatabaseHelper |
| Pattern    | MVC + Repository Pattern           |

---

## Project Structure

```
EmployeeManagement/
├── Controllers/
│   ├── HomeController.cs        # Dashboard
│   └── EmployeeController.cs    # Full CRUD
├── Models/
│   ├── Employee.cs              # Entity + DataAnnotations
│   └── EmployeeFilter.cs        # Filter, Pagination, Stats models
├── Data/
│   ├── DatabaseHelper.cs        # ADO.NET wrapper
│   └── EmployeeRepository.cs    # All DB operations
├── Views/
│   ├── Shared/_Layout.cshtml    # Master layout with sidebar
│   ├── Home/Index.cshtml        # Dashboard
│   └── Employee/
│       ├── Index.cshtml         # List with search/filter/pagination
│       ├── Create.cshtml        # Add form
│       ├── Edit.cshtml          # Edit form
│       ├── Details.cshtml       # Read-only view
│       └── Delete.cshtml        # Confirm deactivation
├── Scripts/SQL/
│   └── EMS_Database_Setup.sql   # Full DB script (tables + SPs + seed data)
└── Web.config                   # Connection string config
```

---

## Setup Instructions

### 1. Database Setup
1. Open **SQL Server Management Studio (SSMS)**
2. Run `Scripts/SQL/EMS_Database_Setup.sql`
3. This creates the `EmployeeManagementDB` database, all tables, stored procedures, and 10 sample employees

### 2. Connection String
Update `Web.config` with your SQL Server details:
```xml
<add name="EMSConnection"
     connectionString="Server=YOUR_SERVER;Database=EmployeeManagementDB;
                       Integrated Security=True;"
     providerName="System.Data.SqlClient" />
```

### 3. Run the Application
1. Open solution in **Visual Studio**
2. Build → Run (`F5`)
3. App opens at `http://localhost:PORT/`

---

## Database Design

### Tables
- **Employees** — core employee data
- **Departments** — department master list
- **AuditLog** — tracks every data change automatically

### Stored Procedures
| Procedure | Purpose |
|---|---|
| `usp_Employee_GetAll` | Paged list with search/filter, returns 2 result sets |
| `usp_Employee_GetById` | Single employee by ID |
| `usp_Employee_Insert` | Insert + audit log |
| `usp_Employee_Update` | Update + audit log |
| `usp_Employee_Delete` | Soft delete + audit log |
| `usp_Employee_EmailExists` | Duplicate email check |
| `usp_Employee_DashboardStats` | Dashboard summary + dept breakdown |
| `usp_Department_GetAll` | Department dropdown list |

---

## Key Design Decisions

**Why ADO.NET instead of Entity Framework?**  
Gives full control over SQL execution, easier to debug stored procedures, and mirrors real enterprise manufacturing applications where raw SQL performance matters.

**Why soft delete?**  
Employee records must be retained for payroll history and audit compliance. Deactivating instead of deleting preserves data integrity.

**Why Repository Pattern?**  
Separates data access from business logic. Controllers stay clean and testable. Easy to swap DB layer if needed.

---

## Author
**Baskar S** — Junior .NET Developer  
