# 📘 Day 29 of SQL: Remaining SQL Topics & Classic Interview Answers

Welcome to **Day 29 of SQL**! 🚀

To complete the SQL masterclass curriculum, today's module covers the remaining advanced analytical features and the most frequently asked SQL interview questions & solutions:

1. **Regular Expressions (`REGEXP` / `RLIKE`)**
2. **JSON Data Handling in SQL (`JSON_OBJECT`, `->>`)**
3. **Pivoting (Conditional Aggregation), `GROUP_CONCAT` & `WITH ROLLUP`**
4. **Running Totals & Moving Averages (Window Frames)**
5. **Classic SQL Interview Questions & Answers**

---

## 📑 Table of Contents
1. [Topic 1: Regular Expressions (REGEXP)](#1-topic-1-regular-expressions-regexp)
2. [Topic 2: JSON Data Handling in SQL](#2-topic-2-json-data-handling-in-sql)
3. [Topic 3: Pivoting, GROUP_CONCAT & WITH ROLLUP](#3-topic-3-pivoting-group_concat--with-rollup)
4. [Topic 4: Running Totals & Moving Averages](#4-topic-4-running-totals--moving-averages)
5. [Topic 5: Classic SQL Interview Q&A Solutions](#5-topic-5-classic-sql-interview-qa-solutions)
6. [Hands-on Practice Script](#6-hands-on-practice-script)
7. [Summary Cheat Sheet](#7-summary-cheat-sheet)

---

## 1. Topic 1: Regular Expressions (`REGEXP`)

While `LIKE` only supports `%` and `_`, **`REGEXP`** (or `RLIKE`) enables full regex pattern matching directly in SQL queries:

| Pattern | Meaning | Example |
| :--- | :--- | :--- |
| `^` | Start of string | `'^H'` (Starts with H) |
| `$` | End of string | `'com$'` (Ends with com) |
| `[0-9]+` | One or more digits | `'[0-9]+@'` (Digits before `@`) |
| `a\|b` | Alternation (a OR b) | `'^(H\|S)'` (Starts with H or S) |

```sql
SELECT emp_name, email FROM employees
WHERE email REGEXP '[0-9]+@';
```

---

## 2. Topic 2: JSON Data Handling in SQL

Modern relational databases (MySQL, PostgreSQL) natively store, validate, and query semi-structured `JSON` columns:
- **`JSON_OBJECT(k, v, ...)`**: Creates a valid JSON object.
- **`col->'$.key'`**: Extracts the JSON value (with quotes).
- **`col->>'$.key'`**: Extracts and **unquotes** the value cleanly for comparisons.

```sql
SELECT username, preferences->>'$.theme' AS ui_theme
FROM user_profiles
WHERE preferences->>'$.theme' = 'dark';
```

---

## 3. Topic 3: Pivoting, `GROUP_CONCAT` & `WITH ROLLUP`

### Conditional Aggregation (SQL Pivot)
Converts row categories into side-by-side summary columns using `CASE WHEN` inside `SUM()` or `COUNT()`:
```sql
SELECT 
    region,
    SUM(CASE WHEN category = 'Electronics' THEN amount ELSE 0 END) AS electronics_sales,
    SUM(CASE WHEN category = 'Furniture'   THEN amount ELSE 0 END) AS furniture_sales
FROM sales
GROUP BY region;
```

### Subtotals & Grand Totals (`WITH ROLLUP`)
Appends hierarchical subtotal rows and a final Grand Total row to `GROUP BY` output:
```sql
SELECT region, category, SUM(amount) AS total_sales
FROM sales
GROUP BY region, category WITH ROLLUP;
```

### String Aggregation (`GROUP_CONCAT`)
Concatenates multiple row values in a group into a single string (equivalent to `STRING_AGG` in PostgreSQL/SQL Server):
```sql
SELECT department, GROUP_CONCAT(DISTINCT emp_name ORDER BY emp_name SEPARATOR ', ') AS team
FROM employees
GROUP BY department;
```

---

## 4. Topic 4: Running Totals & Moving Averages

Using **Window Frames** (`ROWS BETWEEN ...`) inside `OVER(...)`, you can compute cumulative running totals and sliding moving averages:

```sql
SELECT 
    sale_date,
    amount,
    SUM(amount) OVER (ORDER BY sale_date, sale_id) AS running_total,
    ROUND(AVG(amount) OVER (
        ORDER BY sale_date, sale_id
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3_sales
FROM sales;
```

---

## 5. Topic 5: Classic SQL Interview Q&A Solutions

### Q1: How do you find and delete duplicate rows while keeping one copy?
```sql
-- Find Duplicates:
SELECT emp_name, email, COUNT(*) FROM employees
GROUP BY emp_name, email HAVING COUNT(*) > 1;

-- Delete Duplicates (keep lowest emp_id):
DELETE FROM employees
WHERE emp_id IN (
    SELECT emp_id FROM (
        SELECT emp_id, ROW_NUMBER() OVER (PARTITION BY emp_name, email ORDER BY emp_id) AS rn
        FROM employees
    ) t WHERE rn > 1
);
```

### Q2: Find employees who earn MORE than their direct manager
```sql
SELECT e.emp_name AS employee, e.salary, m.emp_name AS manager, m.salary AS mgr_salary
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;
```

### Q3: Find the Top 2 highest salaries per department
```sql
WITH ranked AS (
    SELECT emp_name, department, salary,
           DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT * FROM ranked WHERE rnk <= 2;
```

---

## 6. Hands-on Practice Script

Run [day29_remaining_topics.sql](day29_remaining_topics.sql) to execute all sample tables, analytical queries, and interview solutions end-to-end.

---

## 7. Summary Cheat Sheet

```
+-------------------------------------------------------------------------------+
| Day 29 Remaining Topics & Answers Quick Reference                             |
+-------------------------------------------------------------------------------+
| Regex Search     | WHERE email REGEXP '^[a-z0-9]+@'                           |
| JSON Extract     | SELECT prefs->>'$.theme' FROM user_profiles;               |
| Pivot Columns    | SUM(CASE WHEN category = 'X' THEN amount ELSE 0 END)       |
| Rollup Totals    | GROUP BY col1, col2 WITH ROLLUP;                           |
| Row Concat       | GROUP_CONCAT(col ORDER BY col SEPARATOR ', ')              |
| Running Total    | SUM(amt) OVER (ORDER BY date, id)                          |
| Moving Average   | AVG(amt) OVER (ORDER BY date ROWS BETWEEN 2 PRECEDING ...) |
| Deduplicate Rows | ROW_NUMBER() OVER (PARTITION BY cols ORDER BY id) > 1      |
+-------------------------------------------------------------------------------+
```

---

⭐ **Keep practicing and building real-world database projects!**
