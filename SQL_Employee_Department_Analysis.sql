/*
PROJECT: Employee & Department SQL Analysis
PURPOSE: Practice employee analysis, salary classification, department summaries,
         conditional aggregation, CTEs, derived tables, and SQL views.

SOURCE FILES COMBINED:
1. sql 3.sql
2. sql 4.sql
3. sql query.sql
4. sql 5.sql

IMPORTANT:
- The original queries have been grouped into topic-based sections.
- Query logic has been preserved rather than silently rewritten.
- Review the NOTES section at the end before running the full script.
- The files use different schemas/table names (raju, empl, ordrs, beny,
  prem, employees, departments). Run each section against the matching
  database and table structure.
*/


/* =========================================================
   SECTION 1: BASIC EMPLOYEE AND ORDER QUERIES
   Source: sql 3.sql
   ========================================================= */

-- View all orders from the Raju schema.
SELECT *
FROM raju.ordrs;


-- Classify employees according to salary.
SELECT
    EMPNAME,
    DEPARTMENT,
    SALARY,
    CASE
        WHEN SALARY >= 80000 THEN 'HIGH EARNER'
        WHEN SALARY BETWEEN 50000 AND 80000 THEN 'MID LEVEL'
        ELSE 'ENTRY LEVEL'
    END AS SALARYCATEGORY
FROM empl
ORDER BY
    CASE
        WHEN SALARYCATEGORY = 'ENTRY LEVEL' THEN 3
        WHEN SALARYCATEGORY = 'MID LEVEL' THEN 2
        ELSE 1
    END;


-- Find the maximum salary for each employee ID.
SELECT
    EMPID,
    EMPNAME,
    DEPARTMENT,
    MAX(SALARY) AS MAX
FROM empl
GROUP BY EMPID;


-- Count orders by delivery status using conditional aggregation.
SELECT
    COUNT(CASE WHEN DELIVERYSTATUS = 'DELIVERED' THEN 1 END) AS DELIVERED_ORDERS,
    COUNT(CASE WHEN DELIVERYSTATUS = 'PENDING' THEN 1 END) AS PENDING_ORDERS,
    COUNT(CASE WHEN DELIVERYSTATUS = 'CANCELLED' THEN 1 END) AS CANCELLED_ORDERS
FROM ordrs;


/* =========================================================
   SECTION 2: BONUS, EXPERIENCE LEVEL AND CUSTOM SORTING
   Source: sql 4.sql
   ========================================================= */

-- Display employees in descending department order.
SELECT *
FROM raju.empl
ORDER BY DEPARTMENT DESC;


-- Calculate bonus category and employee experience level.
SELECT
    *,
    CASE
        WHEN PERFORMANCERATING = 5 THEN '20%'
        WHEN PERFORMANCERATING = 4 THEN '10%'
        ELSE '5%'
    END AS BONUS,
    CASE
        WHEN EXPERIENCE > 5 THEN 'SENIOR'
        WHEN EXPERIENCE BETWEEN 2 AND 5 THEN 'INTERMEDIATE'
        ELSE 'JUNIOR'
    END AS LEVEL
FROM EMPL
ORDER BY
    CASE
        WHEN DEPARTMENT = 'IT' THEN 1
        WHEN DEPARTMENT = 'FINANCE' THEN 2
        WHEN DEPARTMENT = 'SALES' THEN 3
        ELSE 4
    END;


/* =========================================================
   SECTION 3: SQL VIEWS AND DEPARTMENT SUMMARY
   Source: sql query.sql
   ========================================================= */

-- View all employee records from the Beny schema.
SELECT *
FROM beny.employees;


-- Create a view combining employee and department details.
CREATE VIEW own AS
SELECT
    e.empid,
    CONCAT(e.firstname, ' ', e.lastname) AS fullname,
    e.email,
    d.dept_name,
    d.location
FROM beny.employees e
JOIN beny.departments d
    ON e.DEPTID = d.deptid;


-- Create a department summary view.
CREATE VIEW vw_departmentsummary AS
SELECT
    d.deptid,
    d.dept_name,
    COUNT(e.empid) AS headcount,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    MAX(e.salary) AS max_salary
FROM departments d
LEFT JOIN employees e
    ON d.deptid = e.deptid
GROUP BY
    d.deptid,
    d.dept_name;


-- Display department summaries, highest average salary first.
SELECT *
FROM vw_departmentsummary
ORDER BY avg_salary DESC;


/* =========================================================
   SECTION 4: CTEs, DEPARTMENT BUDGETS AND SALARY COMPARISONS
   Source: sql 5.sql
   ========================================================= */

-- Display all employees from the Prem schema.
SELECT *
FROM prem.employees;


-- Find employees earning more than their department's average salary.
WITH deptavg AS (
    SELECT
        dept_id,
        AVG(salary) AS avgsalary
    FROM employees
    GROUP BY dept_id
)
SELECT
    e.EMP_ID,
    emp_name,
    d.dept_name,
    e.postion,
    e.salary,
    b.avgsalary
FROM employees e
JOIN deptavg b
    ON e.DEPT_ID = b.dept_id
INNER JOIN departments d
    ON e.dept_id = d.dept_id
WHERE e.salary > b.avgsalary
ORDER BY e.salary DESC;


-- Calculate department salary budgets and headcount,
-- then return departments with a total salary budget above 130000.
WITH depttotals AS (
    SELECT
        dept_id,
        SUM(salary) AS total_budget,
        COUNT(*) AS headcount
    FROM employees
    GROUP BY dept_id
),
highbudgetdepts AS (
    SELECT
        dept_id,
        total_budget,
        headcount
    FROM depttotals
    WHERE total_budget > 130000
)
SELECT *
FROM highbudgetdepts;


-- Calculate department salary budget and headcount using a derived table.
SELECT
    d.dept_id,
    d.dept_name,
    a.budget,
    a.headcount
FROM departments d
JOIN (
    SELECT
        DEPT_ID,
        SUM(salary) AS budget,
        COUNT(*) AS headcount
    FROM employees e
    GROUP BY DEPT_ID
) a
    ON d.dept_id = a.DEPT_ID;


-- Find employees whose salary is above their department average
-- using a derived table.
SELECT
    e.EMP_ID,
    d.dept_id,
    e.emp_name,
    d.dept_name,
    e.POSTION,
    salary,
    b.avgsalary
FROM departments d
JOIN (
    SELECT
        DEPT_ID,
        AVG(salary) AS avgsalary
    FROM employees
    GROUP BY DEPT_ID
) b
    ON d.dept_id = b.DEPT_ID
INNER JOIN employees e
    ON d.dept_id = e.dept_id
WHERE e.salary > b.avgsalary
ORDER BY e.salary DESC;


/* =========================================================
   SECTION 5: REVIEW NOTES BEFORE EXECUTION
   =========================================================

1. Schema and table names:
   The source files refer to different schemas and tables, including
   raju.ordrs, raju.empl, beny.employees, prem.employees, empl,
   ordrs, employees, and departments. Confirm the active database
   and table names before running each section.

2. GROUP BY in Section 1:
   The query selecting EMPID, EMPNAME, DEPARTMENT and MAX(SALARY)
   groups only by EMPID. Depending on the SQL database and its settings,
   EMPNAME and DEPARTMENT may also need to be included in GROUP BY.

3. Salary category alias:
   The salary-category query uses SALARYCATEGORY in ORDER BY.
   Alias support in ORDER BY varies by SQL dialect. If your database
   rejects it, use a subquery/CTE or repeat the CASE expression.

4. Column spelling:
   The source uses the column name "postion" / "POSTION".
   Confirm whether that is the actual column name or a spelling error
   in the database before changing it.

5. View creation:
   CREATE VIEW may fail if a view with the same name already exists.
   Drop/replace syntax differs by database. Check your SQL dialect
   before rerunning the view-creation statements.

6. Conditional aggregation and CASE:
   Confirm the values in DELIVERYSTATUS and PERFORMANCERATING match
   the values used in these queries.

END OF PROJECT SCRIPT
*/

