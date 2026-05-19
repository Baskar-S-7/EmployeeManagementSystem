-- ============================================================
--  Employee Management System — Database Setup Script
--  Author  : Baskar S
--  Created : 2025
--  Purpose : Creates all tables and stored procedures for EMS
-- ============================================================

USE master;
GO

-- Create database if not exists
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'EmployeeManagementDB')
BEGIN
    CREATE DATABASE EmployeeManagementDB;
    PRINT 'Database EmployeeManagementDB created.';
END
GO

USE EmployeeManagementDB;
GO

-- ============================================================
--  TABLE: Departments
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Departments')
BEGIN
    CREATE TABLE Departments
    (
        DepartmentId   INT IDENTITY(1,1) PRIMARY KEY,
        DepartmentName NVARCHAR(50)  NOT NULL UNIQUE,
        IsActive       BIT           NOT NULL DEFAULT 1,
        CreatedOn      DATETIME      NOT NULL DEFAULT GETDATE()
    );

    -- Seed default departments
    INSERT INTO Departments (DepartmentName) VALUES
        ('Information Technology'),
        ('Human Resources'),
        ('Finance'),
        ('Operations'),
        ('Sales'),
        ('Marketing'),
        ('Administration'),
        ('Quality Assurance');

    PRINT 'Departments table created and seeded.';
END
GO

-- ============================================================
--  TABLE: Employees
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Employees')
BEGIN
    CREATE TABLE Employees
    (
        EmployeeId    INT IDENTITY(1,1) PRIMARY KEY,
        EmployeeCode  NVARCHAR(10)   NOT NULL UNIQUE,
        FirstName     NVARCHAR(50)   NOT NULL,
        LastName      NVARCHAR(50)   NOT NULL,
        Email         NVARCHAR(100)  NOT NULL UNIQUE,
        PhoneNumber   NVARCHAR(15)   NOT NULL,
        Department    NVARCHAR(50)   NOT NULL,
        Designation   NVARCHAR(50)   NOT NULL,
        DateOfJoining DATE           NOT NULL,
        Salary        DECIMAL(10,2)  NOT NULL,
        IsActive      BIT            NOT NULL DEFAULT 1,
        Remarks       NVARCHAR(500)  NULL,
        CreatedOn     DATETIME       NOT NULL DEFAULT GETDATE(),
        ModifiedOn    DATETIME       NULL
    );

    PRINT 'Employees table created.';
END
GO

-- ============================================================
--  TABLE: AuditLog  (tracks every insert/update/delete)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AuditLog')
BEGIN
    CREATE TABLE AuditLog
    (
        AuditId      INT IDENTITY(1,1) PRIMARY KEY,
        TableName    NVARCHAR(50)  NOT NULL,
        RecordId     INT           NOT NULL,
        Action       NVARCHAR(10)  NOT NULL,  -- INSERT / UPDATE / DELETE
        ChangedBy    NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER,
        ChangedOn    DATETIME      NOT NULL DEFAULT GETDATE(),
        OldValues    NVARCHAR(MAX) NULL,
        NewValues    NVARCHAR(MAX) NULL
    );

    PRINT 'AuditLog table created.';
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Department_GetAll
-- ============================================================
IF OBJECT_ID('usp_Department_GetAll', 'P') IS NOT NULL
    DROP PROCEDURE usp_Department_GetAll;
GO

CREATE PROCEDURE usp_Department_GetAll
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentName
    FROM   Departments
    WHERE  IsActive = 1
    ORDER  BY DepartmentName;
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_GetAll
--  Returns: Table 1 = paged rows | Table 2 = total count
-- ============================================================
IF OBJECT_ID('usp_Employee_GetAll', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_GetAll;
GO

CREATE PROCEDURE usp_Employee_GetAll
    @SearchTerm  NVARCHAR(100) = NULL,
    @Department  NVARCHAR(50)  = NULL,
    @IsActive    BIT           = NULL,
    @PageNumber  INT           = 1,
    @PageSize    INT           = 10
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    -- Result set 1: paged data
    SELECT
        EmployeeId,
        EmployeeCode,
        FirstName,
        LastName,
        Email,
        PhoneNumber,
        Department,
        Designation,
        DateOfJoining,
        Salary,
        IsActive,
        Remarks,
        CreatedOn,
        ModifiedOn
    FROM Employees
    WHERE
        (@SearchTerm IS NULL OR
            FirstName    LIKE '%' + @SearchTerm + '%' OR
            LastName     LIKE '%' + @SearchTerm + '%' OR
            Email        LIKE '%' + @SearchTerm + '%' OR
            EmployeeCode LIKE '%' + @SearchTerm + '%' OR
            Designation  LIKE '%' + @SearchTerm + '%')
        AND (@Department IS NULL OR Department = @Department)
        AND (@IsActive   IS NULL OR IsActive   = @IsActive)
    ORDER BY CreatedOn DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

    -- Result set 2: total count (for pagination)
    SELECT COUNT(*) AS TotalCount
    FROM Employees
    WHERE
        (@SearchTerm IS NULL OR
            FirstName    LIKE '%' + @SearchTerm + '%' OR
            LastName     LIKE '%' + @SearchTerm + '%' OR
            Email        LIKE '%' + @SearchTerm + '%' OR
            EmployeeCode LIKE '%' + @SearchTerm + '%' OR
            Designation  LIKE '%' + @SearchTerm + '%')
        AND (@Department IS NULL OR Department = @Department)
        AND (@IsActive   IS NULL OR IsActive   = @IsActive);
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_GetById
-- ============================================================
IF OBJECT_ID('usp_Employee_GetById', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_GetById;
GO

CREATE PROCEDURE usp_Employee_GetById
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        EmployeeId, EmployeeCode, FirstName, LastName,
        Email, PhoneNumber, Department, Designation,
        DateOfJoining, Salary, IsActive, Remarks,
        CreatedOn, ModifiedOn
    FROM  Employees
    WHERE EmployeeId = @EmployeeId;
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_Insert
-- ============================================================
IF OBJECT_ID('usp_Employee_Insert', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_Insert;
GO

CREATE PROCEDURE usp_Employee_Insert
    @EmployeeCode  NVARCHAR(10),
    @FirstName     NVARCHAR(50),
    @LastName      NVARCHAR(50),
    @Email         NVARCHAR(100),
    @PhoneNumber   NVARCHAR(15),
    @Department    NVARCHAR(50),
    @Designation   NVARCHAR(50),
    @DateOfJoining DATE,
    @Salary        DECIMAL(10,2),
    @IsActive      BIT,
    @Remarks       NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Employees
        (EmployeeCode, FirstName, LastName, Email, PhoneNumber,
         Department, Designation, DateOfJoining, Salary, IsActive, Remarks, CreatedOn)
    VALUES
        (@EmployeeCode, @FirstName, @LastName, @Email, @PhoneNumber,
         @Department, @Designation, @DateOfJoining, @Salary, @IsActive, @Remarks, GETDATE());

    DECLARE @NewId INT = SCOPE_IDENTITY();

    -- Audit log
    INSERT INTO AuditLog (TableName, RecordId, Action, NewValues)
    VALUES ('Employees', @NewId, 'INSERT',
            'Code:' + @EmployeeCode + ' | Name:' + @FirstName + ' ' + @LastName);

    SELECT @NewId;   -- return new ID to C# caller
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_Update
-- ============================================================
IF OBJECT_ID('usp_Employee_Update', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_Update;
GO

CREATE PROCEDURE usp_Employee_Update
    @EmployeeId    INT,
    @EmployeeCode  NVARCHAR(10),
    @FirstName     NVARCHAR(50),
    @LastName      NVARCHAR(50),
    @Email         NVARCHAR(100),
    @PhoneNumber   NVARCHAR(15),
    @Department    NVARCHAR(50),
    @Designation   NVARCHAR(50),
    @DateOfJoining DATE,
    @Salary        DECIMAL(10,2),
    @IsActive      BIT,
    @Remarks       NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Employees
    SET
        EmployeeCode  = @EmployeeCode,
        FirstName     = @FirstName,
        LastName      = @LastName,
        Email         = @Email,
        PhoneNumber   = @PhoneNumber,
        Department    = @Department,
        Designation   = @Designation,
        DateOfJoining = @DateOfJoining,
        Salary        = @Salary,
        IsActive      = @IsActive,
        Remarks       = @Remarks,
        ModifiedOn    = GETDATE()
    WHERE EmployeeId = @EmployeeId;

    -- Audit log
    INSERT INTO AuditLog (TableName, RecordId, Action, NewValues)
    VALUES ('Employees', @EmployeeId, 'UPDATE',
            'Code:' + @EmployeeCode + ' | Name:' + @FirstName + ' ' + @LastName);
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_Delete  (soft delete)
-- ============================================================
IF OBJECT_ID('usp_Employee_Delete', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_Delete;
GO

CREATE PROCEDURE usp_Employee_Delete
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Soft delete: mark inactive instead of removing data
    UPDATE Employees
    SET    IsActive = 0, ModifiedOn = GETDATE()
    WHERE  EmployeeId = @EmployeeId;

    -- Audit log
    INSERT INTO AuditLog (TableName, RecordId, Action, NewValues)
    VALUES ('Employees', @EmployeeId, 'DELETE', 'Soft-deleted: IsActive set to 0');
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_EmailExists
-- ============================================================
IF OBJECT_ID('usp_Employee_EmailExists', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_EmailExists;
GO

CREATE PROCEDURE usp_Employee_EmailExists
    @Email     NVARCHAR(100),
    @ExcludeId INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(*)
    FROM   Employees
    WHERE  Email = @Email
      AND  EmployeeId <> @ExcludeId;
END
GO

-- ============================================================
--  STORED PROCEDURE: usp_Employee_DashboardStats
--  Returns: Table 1 = summary | Table 2 = dept breakdown
-- ============================================================
IF OBJECT_ID('usp_Employee_DashboardStats', 'P') IS NOT NULL
    DROP PROCEDURE usp_Employee_DashboardStats;
GO

CREATE PROCEDURE usp_Employee_DashboardStats
AS
BEGIN
    SET NOCOUNT ON;

    -- Result set 1: overall summary
    SELECT
        COUNT(*)                                              AS TotalEmployees,
        SUM(CASE WHEN IsActive = 1 THEN 1 ELSE 0 END)        AS ActiveEmployees,
        SUM(CASE WHEN IsActive = 0 THEN 1 ELSE 0 END)        AS InactiveEmployees,
        SUM(CASE WHEN MONTH(DateOfJoining) = MONTH(GETDATE())
                  AND YEAR(DateOfJoining)  = YEAR(GETDATE())
                  AND IsActive = 1
             THEN 1 ELSE 0 END)                               AS NewJoineesThisMonth,
        ISNULL(AVG(CASE WHEN IsActive=1 THEN Salary END), 0) AS AverageSalary
    FROM Employees;

    -- Result set 2: department-wise active headcount
    SELECT
        Department,
        COUNT(*) AS EmpCount
    FROM  Employees
    WHERE IsActive = 1
    GROUP BY Department
    ORDER BY EmpCount DESC;
END
GO

-- ============================================================
--  Sample data (10 employees for testing)
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM Employees)
BEGIN
    INSERT INTO Employees
        (EmployeeCode,FirstName,LastName,Email,PhoneNumber,Department,Designation,DateOfJoining,Salary,IsActive)
    VALUES
        ('EMP001','Arjun',   'Kumar',    'arjun.kumar@ems.com',    '9876543210','Information Technology','Software Developer',  '2023-06-01',45000,1),
        ('EMP002','Priya',   'Sharma',   'priya.sharma@ems.com',   '9876543211','Human Resources',       'HR Executive',        '2022-03-15',38000,1),
        ('EMP003','Rahul',   'Verma',    'rahul.verma@ems.com',    '9876543212','Finance',               'Accountant',          '2021-11-10',42000,1),
        ('EMP004','Sneha',   'Patel',    'sneha.patel@ems.com',    '9876543213','Operations',            'Operations Lead',     '2020-07-20',55000,1),
        ('EMP005','Vikram',  'Singh',    'vikram.singh@ems.com',   '9876543214','Sales',                 'Sales Executive',     '2023-01-05',35000,1),
        ('EMP006','Meena',   'Iyer',     'meena.iyer@ems.com',     '9876543215','Information Technology','QA Engineer',         '2022-09-12',40000,1),
        ('EMP007','Karthik', 'Rajan',    'karthik.rajan@ems.com',  '9876543216','Marketing',             'Marketing Executive', '2023-04-01',37000,1),
        ('EMP008','Divya',   'Nair',     'divya.nair@ems.com',     '9876543217','Administration',        'Admin Assistant',     '2021-05-22',30000,1),
        ('EMP009','Suresh',  'Babu',     'suresh.babu@ems.com',    '9876543218','Quality Assurance',     'QA Analyst',          '2022-12-01',41000,1),
        ('EMP010','Lakshmi', 'Devi',     'lakshmi.devi@ems.com',   '9876543219','Finance',               'Finance Manager',     '2019-08-15',65000,1);

    PRINT '10 sample employees inserted.';
END
GO

PRINT 'EMS Database setup completed successfully!';
GO
