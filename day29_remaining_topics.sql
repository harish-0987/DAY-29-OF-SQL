-- ====================================================================
-- DAY 29 OF SQL: REMAINING SQL TOPICS & INTERVIEW SOLUTIONS
-- Topics Covered:
--   1. Regular Expressions in SQL (REGEXP / RLIKE)
--   2. JSON Data Handling in SQL (JSON_OBJECT, JSON_EXTRACT, ->>)
--   3. Conditional Aggregation (Pivot), GROUP_CONCAT & WITH ROLLUP
--   4. Running Totals & Moving Averages (Window Frame Clauses)
--   5. Top Classic SQL Interview Questions & Answers
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE & SAMPLE TABLES
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day29_db;
USE day29_db;

DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS user_profiles;
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    manager_id INT NULL
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    sale_date DATE NOT NULL,
    region VARCHAR(30) NOT NULL,
    category VARCHAR(30) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL
);

CREATE TABLE user_profiles (
    user_id INT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    preferences JSON NOT NULL
);

INSERT INTO employees (emp_name, email, department, salary, manager_id) VALUES
('Harish', 'harish99@gmail.com',   'Engineering', 95000.00, NULL),
('Rahul',  'rahul.s@company.com',  'Engineering', 98000.00, 1),   -- Earns more than manager Harish
('Priya',  'priya_v@yahoo.com',    'HR',          60000.00, 1),
('Amit',   'amit2026@gmail.com',   'Engineering', 82000.00, 1),
('Sneha',  'sneha@company.com',    'Finance',     76000.00, 1),
('Rahul',  'rahul.s@company.com',  'Engineering', 98000.00, 1);   -- Intentional duplicate for Q&A demo

INSERT INTO sales (sale_date, region, category, amount) VALUES
('2026-01-05', 'South', 'Electronics', 12000.00),
('2026-01-12', 'North', 'Furniture',    8000.00),
('2026-01-20', 'South', 'Furniture',    5000.00),
('2026-02-04', 'North', 'Electronics', 15000.00),
('2026-02-14', 'South', 'Electronics', 10000.00),
('2026-03-01', 'North', 'Electronics', 18000.00);

INSERT INTO user_profiles VALUES
(1, 'harish_dev', JSON_OBJECT('theme', 'dark', 'language', 'en', 'notifications', TRUE)),
(2, 'rahul_data', JSON_OBJECT('theme', 'light', 'language', 'en', 'notifications', FALSE));


-- ====================================================================
-- TOPIC 1: REGULAR EXPRESSIONS (REGEXP / RLIKE)
-- ====================================================================

-- Query 1: Find emails that contain digits before '@'
SELECT emp_name, email
FROM employees
WHERE email REGEXP '[0-9]+@';

-- Query 2: Find names starting with 'H' or 'S' and ending with 'h' or 'a'
SELECT emp_name
FROM employees
WHERE emp_name REGEXP '^(H|S).*(h|a)$';


-- ====================================================================
-- TOPIC 2: JSON DATA HANDLING IN SQL
-- ====================================================================

-- Query 3: Extract values directly from JSON columns using ->> (unquoted)
SELECT 
    username,
    preferences->>'$.theme' AS ui_theme,
    preferences->>'$.language' AS preferred_lang
FROM user_profiles
WHERE preferences->>'$.theme' = 'dark';


-- ====================================================================
-- TOPIC 3: PIVOT (CONDITIONAL AGGREGATION), GROUP_CONCAT & WITH ROLLUP
-- ====================================================================

-- Query 4: Pivot Rows into Columns (Revenue by Region across Categories)
SELECT 
    region,
    SUM(CASE WHEN category = 'Electronics' THEN amount ELSE 0 END) AS electronics_sales,
    SUM(CASE WHEN category = 'Furniture'   THEN amount ELSE 0 END) AS furniture_sales,
    SUM(amount) AS total_region_sales
FROM sales
GROUP BY region;

-- Query 5: WITH ROLLUP - Automatically generates subtotals and a Grand Total row
SELECT 
    COALESCE(region, 'ALL REGIONS (GRAND TOTAL)') AS region,
    COALESCE(category, 'Region Subtotal') AS category,
    SUM(amount) AS total_sales
FROM sales
GROUP BY region, category WITH ROLLUP;

-- Query 6: GROUP_CONCAT - Combine multiple row values into one comma-separated string
SELECT 
    department,
    GROUP_CONCAT(DISTINCT emp_name ORDER BY emp_name ASC SEPARATOR ', ') AS team_members
FROM employees
GROUP BY department;


-- ====================================================================
-- TOPIC 4: RUNNING TOTALS & MOVING AVERAGES (WINDOW FRAMES)
-- ====================================================================

-- Query 7: Cumulative Running Total & 3-Transaction Moving Average of Sales
SELECT 
    sale_id,
    sale_date,
    amount,
    SUM(amount) OVER (ORDER BY sale_date, sale_id) AS running_total,
    ROUND(AVG(amount) OVER (
        ORDER BY sale_date, sale_id
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3_sales
FROM sales;


-- ====================================================================
-- TOPIC 5: CLASSIC SQL INTERVIEW QUESTIONS & ANSWERS
-- ====================================================================

-- Answer 1: Find Duplicate Employees (by emp_name and email)
SELECT emp_name, email, COUNT(*) AS duplicate_count
FROM employees
GROUP BY emp_name, email
HAVING COUNT(*) > 1;

-- Answer 2: Delete Duplicate Rows while keeping the lowest emp_id
DELETE FROM employees
WHERE emp_id IN (
    SELECT emp_id FROM (
        SELECT 
            emp_id,
            ROW_NUMBER() OVER (PARTITION BY emp_name, email ORDER BY emp_id ASC) AS rn
        FROM employees
    ) AS dup_check
    WHERE rn > 1
);

-- Answer 3: Find Employees Earning MORE Than Their Direct Manager
SELECT 
    e.emp_name AS employee,
    e.salary AS employee_salary,
    m.emp_name AS manager,
    m.salary AS manager_salary
FROM employees e
INNER JOIN employees m ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- Answer 4: Find the Top 2 Highest Salaries in Each Department
WITH ranked_salaries AS (
    SELECT 
        emp_name,
        department,
        salary,
        DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT emp_name, department, salary, rnk
FROM ranked_salaries
WHERE rnk <= 2;
