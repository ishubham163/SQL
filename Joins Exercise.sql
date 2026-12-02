CREATE DATABASE IF NOT EXISTS join_practice;
USE join_practice;

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    department_id INT,
    salary DECIMAL(10,2),
    manager_id INT,
    FOREIGN KEY (department_id)
        REFERENCES departments(department_id),
    FOREIGN KEY (manager_id)
        REFERENCES employees(employee_id)
);

INSERT INTO departments VALUES
    (10, 'IT', 'Noida'),
    (20, 'HR', 'Delhi'),
    (30, 'Sales', 'Noida'),
    (40, 'Finance', 'Delhi'),
    (50, 'Marketing', 'Gurugram');

INSERT INTO employees VALUES
    (101, 'Amit', 10, 65000, NULL),
    (102, 'Neha', 10, 50000, 101),
    (103, 'Ravi', 20, 45000, NULL),
    (104, 'Priya', 20, 55000, 103),
    (105, 'Karan', 30, 40000, NULL),
    (106, 'Simran', NULL, 35000, 101),
    (107, 'Anjali', 10, 65000, 101),
    (108, 'Vikram', NULL, 42000, NULL);

select * from departments;
select * from employees;

-- 01. Employees who belong to a department (names and department names)

SELECT e.employee_name, d.department_name
FROM employees e
INNER JOIN departments d
    ON e.department_id = d.department_id;
    
-- 02. Every employee, including those without a department

SELECT e.employee_name, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id;

-- 03. Every department, including empty departments, with employee names

SELECT d.department_name, e.employee_name
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id;

-- 04. Employees who have not been assigned any department

SELECT e.employee_id, e.employee_name, e.salary, e.manager_id
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_id IS NULL;

-- 05. Departments that have no employees

SELECT d.department_id, d.department_name, d.location
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- 06. Employees working in Noida-based departments

SELECT e.employee_name, d.department_name, d.location
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.location = 'Noida';

-- 07. IT employees earning more than 55,000

SELECT e.employee_name, d.department_name, e.salary
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_name = 'IT'
AND e.salary > 55000;

-- 08. Employee names, department names, and salaries (highest salary first)

SELECT e.employee_name, d.department_name, e.salary
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_name IS NOT NULL
ORDER BY e.salary DESC;

-- 09. Every possible employee–department pairing (CROSS JOIN)

SELECT e.employee_name, d.department_name
FROM employees e
CROSS JOIN departments d;

-- 10. All employees and departments, including unmatched records on both sides

SELECT e.employee_name, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
UNION
SELECT e.employee_name, d.department_name
FROM employees e
RIGHT JOIN departments d
    ON e.department_id = d.department_id;

-- 11. Count employees in each department, including empty departments

SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- 12. Total salary expense per department, showing 0 for empty departments

SELECT d.department_id, d.department_name, COALESCE(SUM(e.salary),0) AS total_salary
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- 13. Departments with at least two employees

SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS employee_count
FROM departments d
INNER JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) >=2;

-- 14. Average salary for each department with employees

SELECT d.department_id, d.department_name, AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- 15. Highest-paid employee(s) in each department, including ties

WITH ranked_employees AS (
    SELECT
        e.employee_id,
        e.employee_name,
        d.department_name,
        e.salary,
        RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
    INNER JOIN departments d
        ON e.department_id = d.department_id
)
SELECT employee_id, employee_name, department_name, salary
FROM ranked_employees
WHERE rnk = 1;

-- 16. Employees earning more than their department average

SELECT e.employee_name, d.department_name, e.salary
FROM employees e
INNER JOIN departments d
    ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e.department_id
);

-- 17. Every employee with their manager name, including employees without a manager

SELECT e.employee_name AS employee_name, m.employee_name AS manager_name
FROM employees e
LEFT JOIN employees m
	ON e.manager_id = m.employee_id;

-- 18. Pairs of employees in the same department without duplicate or reversed pairs

SELECT
	e1.employee_name AS employee_1,
    e2.employee_name AS employee_2,
    d.department_name
FROM employees e1
INNER JOIN employees e2
	ON e1.department_id = e2.department_id
    AND e1.employee_id < e2.employee_id
INNER JOIN departments d
	ON e1.department_id = d.department_id;
    
-- 19. All departments and only employees earning over 50,000, retaining empty/non-qualifying departments

SELECT d.department_name, e.employee_name, e.salary
FROM departments d
LEFT JOIN employees e
	ON d.department_id = e.department_id
    AND e.salary > 50000;

-- 20. Managers with at least two direct reports

SELECT
    m.employee_id AS manager_id,
    m.employee_name AS manager_name,
    COUNT(e.employee_id) AS direct_reports
FROM employees m
INNER JOIN employees e
    ON m.employee_id = e.manager_id
GROUP BY m.employee_id, m.employee_name
HAVING COUNT(e.employee_id) >= 2;