-- =============================================================================
-- Desert Ninjas — Workforce & Salary Analysis (MySQL)
-- Big Data & AI Bootcamp · Project 2 · Team "Desert Ninjas"
--
-- Scenario: an Aramco-style company wants to (1) assess gender-equality in
-- employment, (2) plan a 20% reduction of its annual salary spend, and
-- (3) design a year-end bonus plan capped at $50M.
--
-- Dataset: the classic MySQL "employees" sample database
--   https://dev.mysql.com/doc/employee/en/
-- Tables used: employees, salaries, dept_emp, departments, titles
--
-- Note: "current" employees are approximated as those whose salary record
-- spans the snapshot date 2000-12-31 (from_date < date < to_date).
-- =============================================================================


-- =============================================================================
-- CASE STUDY 1 — Gender-equality assessment
-- =============================================================================

-- 1.1  Total number of male and female current employees.
SELECT gender, COUNT(DISTINCT e.emp_no) AS employee_count
FROM employees e
JOIN salaries s ON e.emp_no = s.emp_no
WHERE s.from_date < '2000-12-31'
  AND s.to_date   > '2000-12-31'
GROUP BY gender;

-- 1.2  Male/female employees hired in the 5 years before the snapshot.
SELECT gender, COUNT(*) AS hired_count
FROM employees
WHERE hire_date BETWEEN '1995-12-31' AND '2000-12-31'
GROUP BY gender;

-- 1.3  Gender ratio per department (most-represented first).
SELECT d.dept_name, e.gender, COUNT(*) AS employee_count
FROM employees e
JOIN dept_emp de  ON e.emp_no  = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
WHERE e.hire_date BETWEEN '1995-12-31' AND '2000-12-31'
GROUP BY d.dept_name, e.gender
ORDER BY employee_count DESC;

-- 1.4  Average salary per department, broken down by job title and gender.
SELECT d.dept_name,
       t.title,
       e.gender,
       COUNT(e.gender)  AS headcount,
       AVG(s.salary)    AS avg_salary
FROM employees e
JOIN dept_emp de   ON e.emp_no  = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
JOIN salaries s    ON de.emp_no  = s.emp_no
JOIN titles t      ON de.emp_no  = t.emp_no
WHERE e.hire_date BETWEEN '1995-12-31' AND '2000-12-31'
GROUP BY e.gender, d.dept_name, t.title   -- fixed: original had a stray "by" here
ORDER BY avg_salary DESC;


-- =============================================================================
-- CASE STUDY 2 — Plan a 20% reduction of the annual salary spend
-- =============================================================================

-- 2.1  Master view: join everything needed to reason about current contracts.
SELECT s.emp_no,
       e.gender,
       d.dept_name,
       t.title,
       s.salary,
       s.from_date,
       s.to_date
FROM employees e
JOIN dept_emp de   ON e.emp_no  = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
JOIN salaries s    ON de.emp_no  = s.emp_no
JOIN titles t      ON de.emp_no  = t.emp_no
WHERE s.from_date < '2000-12-31'
  AND s.to_date   > '2000-12-31'
GROUP BY s.emp_no;

-- 2.2  Total current annual salary spend  (baseline: ~5,842,453,395).
SELECT SUM(salary) AS total_salary_spend,
       MAX(from_date) AS latest_contract_start
FROM salaries
WHERE from_date < '2000-12-31'
  AND to_date   > '2000-12-31';

-- 2.3  Target saving = 20% of the current salary spend.
SELECT SUM(salary) * 0.20 AS target_saving
FROM salaries
WHERE from_date < '2000-12-31'
  AND to_date   > '2000-12-31';


-- =============================================================================
-- CASE STUDY 3 — Year-end bonus plan (total bonus capped at $50M)
-- =============================================================================

-- 3.1  Current contracts with gender/department/title context (bonus basis).
SELECT s.emp_no,
       e.gender,
       d.dept_name,
       t.title,
       s.salary,
       s.from_date,
       s.to_date
FROM employees e
JOIN dept_emp de   ON e.emp_no  = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
JOIN salaries s    ON de.emp_no  = s.emp_no
JOIN titles t      ON de.emp_no  = t.emp_no
WHERE s.from_date < '2000-12-31'
  AND s.to_date   > '2000-12-31'
GROUP BY s.emp_no;

-- 3.2  Years of experience per employee, proxied by number of salary records.
SELECT emp_no, COUNT(from_date) AS years_of_experience
FROM salaries
WHERE from_date < '2000-12-31'
GROUP BY emp_no;

-- 3.3  Contracts expiring just after the snapshot (renewal/bonus candidates).
SELECT emp_no, salary, from_date, to_date
FROM salaries
WHERE to_date BETWEEN '2000-12-31' AND '2001-02-01';
