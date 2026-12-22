-- ============================================================================
-- HR EMPLOYEE ATTRITION & WORKFORCE ANALYTICS
-- Beginner-Friendly SQL Analysis Script (MySQL 8.0+)
-- Table Name: hr_employees (imported from hr_cleaned.csv)
-- ============================================================================
-- SECTION 0: DATABASE SETUP & HOW TO UPLOAD hr_cleaned.csv INTO MYSQL
-- ============================================================================
-- Step 1: Create the database and select it.
CREATE DATABASE IF NOT EXISTS hr_analytics;
USE hr_analytics;

-- Step 2: Create the table structure (columns match hr_cleaned.csv).
DROP TABLE IF EXISTS hr_employees;
CREATE TABLE hr_employees (
    Age INT,
    Attrition VARCHAR(10),
    BusinessTravel VARCHAR(50),
    DailyRate INT,
    Department VARCHAR(50),
    DistanceFromHome INT,
    Education INT,
    EducationField VARCHAR(50),
    EmployeeNumber INT PRIMARY KEY,
    EnvironmentSatisfaction INT,
    Gender VARCHAR(20),
    HourlyRate INT,
    JobInvolvement INT,
    JobLevel INT,
    JobRole VARCHAR(50),
    JobSatisfaction INT,
    MaritalStatus VARCHAR(20),
    MonthlyIncome INT,
    MonthlyRate INT,
    NumCompaniesWorked INT,
    OverTime VARCHAR(10),
    PercentSalaryHike INT,
    PerformanceRating INT,
    RelationshipSatisfaction INT,
    StockOptionLevel INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    WorkLifeBalance INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    Attrition_Flag INT
);

-- Step 3: Upload hr_cleaned.csv into `hr_employees`.
--   Option A (MySQL Workbench):
--     1. Right-click `hr_employees` in the left panel -> Table Data Import Wizard
--     2. Browse and select `hr_cleaned.csv`
--     3. Choose "Use existing table: hr_analytics.hr_employees" -> Next -> Finish
--
--   Option B (SQL command using LOAD DATA LOCAL INFILE):
--     Replace the file path below with the actual location of hr_cleaned.csv.
--     LOAD DATA LOCAL INFILE '/path/to/hr_cleaned.csv'
--     INTO TABLE hr_employees
--     FIELDS TERMINATED BY ','
--     ENCLOSED BY '"'
--     LINES TERMINATED BY '\n'
--     IGNORE 1 ROWS;

-- ============================================================================
-- HOW TO READ THIS FILE:
-- Every query below is kept short, simple, and easy to explain.
-- We still cover all required SQL topics:
--   1. SELECT, WHERE, GROUP BY, HAVING  -> Queries 1 to 6
--   2. CASE WHEN                        -> Queries 7 and 8
--   3. JOIN                             -> Query 9
--   4. Subqueries                       -> Queries 10 and 11
--   5. CTE (WITH clause)                -> Query 12
--   6. Date functions                   -> Query 13
--   7. Window functions & Ranking       -> Queries 14 and 15
-- ============================================================================


-- 1. Total Employees (Basic SELECT & COUNT)
-- Question: How many employees are in our dataset?
SELECT COUNT(*) AS total_employees
FROM hr_employees;


-- 2. Attrition Count & Rate (Basic SUM & AVG)
-- Question: How many employees left, and what is the overall attrition rate?
SELECT
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees;


-- 3. Employees Who Left (Basic WHERE)
-- Question: What is the average age and salary of employees who left?
SELECT
    COUNT(*) AS employees_left,
    ROUND(AVG(Age), 1) AS avg_age,
    ROUND(AVG(MonthlyIncome), 2) AS avg_salary
FROM hr_employees
WHERE Attrition = 'Yes';


-- 4. Attrition by Department (GROUP BY & ORDER BY)
-- Question: Which departments have the highest attrition rate?
SELECT
    Department,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY Department
ORDER BY attrition_rate_pct DESC;


-- 5. Attrition by Job Role (GROUP BY & HAVING)
-- Question: Which job roles have more than 20 employees leaving?
SELECT
    JobRole,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY JobRole
HAVING SUM(Attrition_Flag) > 20
ORDER BY employees_left DESC;


-- 6. Overtime Impact (GROUP BY)
-- Question: Do employees working overtime leave more often?
SELECT
    OverTime,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY OverTime;


-- 7. Attrition by Salary Group (CASE WHEN)
-- Question: Does lower salary lead to higher attrition?
SELECT
    CASE
        WHEN MonthlyIncome < 3000 THEN 'Low (< $3,000)'
        WHEN MonthlyIncome <= 6000 THEN 'Medium ($3,000 - $6,000)'
        ELSE 'High (> $6,000)'
    END AS salary_group,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY salary_group
ORDER BY attrition_rate_pct DESC;


-- 8. Attrition by Age Group (CASE WHEN)
-- Question: Which age group leaves the company the most?
SELECT
    CASE
        WHEN Age < 30 THEN 'Under 30'
        WHEN Age <= 40 THEN '30 to 40'
        ELSE 'Over 40'
    END AS age_group,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY age_group
ORDER BY attrition_rate_pct DESC;


-- 9. Education Level Names (Simple JOIN)
-- Question: How does attrition vary by education level?
DROP TABLE IF EXISTS education_names;
CREATE TABLE education_names (
    code INT,
    label VARCHAR(30)
);

INSERT INTO education_names VALUES
    (1, 'Below College'),
    (2, 'College'),
    (3, 'Bachelor'),
    (4, 'Master'),
    (5, 'Doctor');

SELECT
    en.label AS education_level,
    COUNT(*) AS total_employees,
    SUM(e.Attrition_Flag) AS employees_left,
    ROUND(AVG(e.Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees e
JOIN education_names en
    ON e.Education = en.code
GROUP BY en.label
ORDER BY attrition_rate_pct DESC;


-- 10. Below Average Salary (Simple Subquery)
-- Question: How many people who earn below average left the company?
SELECT
    Attrition,
    COUNT(*) AS employee_count
FROM hr_employees
WHERE MonthlyIncome < (SELECT AVG(MonthlyIncome) FROM hr_employees)
GROUP BY Attrition;


-- 11. Job Roles Above Company Average Attrition (Subquery with HAVING)
-- Question: Which job roles have a higher attrition rate than the company overall?
SELECT
    JobRole,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM hr_employees
GROUP BY JobRole
HAVING AVG(Attrition_Flag) > (SELECT AVG(Attrition_Flag) FROM hr_employees)
ORDER BY attrition_rate_pct DESC;


-- 12. Work-Life Balance Check (Simple CTE)
-- Question: How does Work-Life Balance score affect attrition?
WITH wlb_table AS (
    SELECT
        Attrition_Flag,
        CASE WorkLifeBalance
            WHEN 1 THEN '1 - Bad'
            WHEN 2 THEN '2 - Good'
            WHEN 3 THEN '3 - Better'
            WHEN 4 THEN '4 - Best'
        END AS wlb_rating
    FROM hr_employees
)
SELECT
    wlb_rating,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct
FROM wlb_table
GROUP BY wlb_rating
ORDER BY wlb_rating;


-- 13. Estimated Hiring Year (Simple Date Function)
-- Question: What is the attrition count by estimated hiring year?
-- Note: Uses 2026 minus YearsAtCompany to estimate the hire year.
SELECT
    YEAR(DATE_SUB('2026-12-31', INTERVAL YearsAtCompany YEAR)) AS hire_year,
    COUNT(*) AS total_employees,
    SUM(Attrition_Flag) AS employees_left
FROM hr_employees
GROUP BY hire_year
ORDER BY hire_year DESC;


-- 14. Rank Departments by Attrition (Simple Window Function - RANK)
-- Question: Rank the departments from highest to lowest attrition rate.
SELECT
    Department,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct,
    RANK() OVER (ORDER BY AVG(Attrition_Flag) DESC) AS attrition_rank
FROM hr_employees
GROUP BY Department;


-- 15. Rank Job Roles by Attrition (Simple Window Function - DENSE_RANK)
-- Question: Rank all job roles from highest to lowest turnover.
SELECT
    JobRole,
    SUM(Attrition_Flag) AS employees_left,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate_pct,
    DENSE_RANK() OVER (ORDER BY AVG(Attrition_Flag) DESC) AS role_rank
FROM hr_employees
GROUP BY JobRole;
