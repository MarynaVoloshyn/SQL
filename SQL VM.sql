/*SQL степ-проект  
by VM*/

/*1. Покажіть середню зарплату співробітників за кожен рік, до 2002 року.*/
SELECT 
    YEAR(from_date) AS each_year,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees.salaries
WHERE from_date < '2005-01-01'
GROUP BY YEAR(from_date)
ORDER BY each_year;

/*2. Покажіть середню зарплату співробітників по кожному відділу. Примітка: потрібно розрахувати по поточній зарплаті, 
та поточному відділу співробітників*/
SELECT 
    dpm.dept_name,
    ROUND(AVG(sal.salary), 2) AS avg_salary
FROM employees.salaries sal
INNER JOIN employees.dept_emp dept
    ON sal.emp_no = dept.emp_no
INNER JOIN employees.departments dpm 
    ON dept.dept_no = dpm.dept_no
WHERE sal.to_date > CURRENT_DATE
  AND dept.to_date > CURRENT_DATE
GROUP BY dpm.dept_name
ORDER BY avg_salary DESC;

/*3. Покажіть середню зарплату співробітників по кожному відділу за кожний рік*/
SELECT 
    dpm.dept_name,
    YEAR(sal.from_date) AS salary_year,
    ROUND(AVG(sal.salary), 2) AS avg_salary
FROM employees.salaries sal
	INNER JOIN employees.dept_emp dept 
		ON sal.emp_no = dept.emp_no
	INNER JOIN employees.departments dpm 
		ON dept.dept_no = dpm.dept_no
	WHERE sal.to_date > sal.from_date 
	GROUP BY dpm.dept_name, YEAR(sal.from_date)
	ORDER BY dpm.dept_name, salary_year;
    
    -- var 2
    SELECT 
    dpm.dept_name,
    YEAR(sal.from_date) AS salary_year,
    ROUND(AVG(sal.salary), 2) AS avg_salary
	FROM employees.salaries sal
		INNER JOIN employees.dept_emp dept 
			ON sal.emp_no = dept.emp_no
		AND sal.from_date <= dept.to_date
		AND sal.to_date >= dept.from_date
		INNER JOIN employees.departments dpm 
			ON dept.dept_no = dpm.dept_no
		GROUP BY dpm.dept_name, YEAR(sal.from_date)
		ORDER BY dpm.dept_name, salary_year;

/*4. Покажіть відділи в яких зараз працює більше 15000 співробітників.*/
SELECT 
    dpm.dept_name,
    COUNT(dept.emp_no) AS num_employees
FROM employees.dept_emp dept
	INNER JOIN employees.departments dpm
		ON dept.dept_no = dpm.dept_no
	WHERE dept.to_date > CURRENT_DATE
	GROUP BY dpm.dept_name
	HAVING COUNT(dept.emp_no) > 15000
	ORDER BY num_employees DESC;
    
    -- var 2 - temporary table
CREATE TEMPORARY TABLE temp_large_departments 
AS
SELECT 
    dpm.dept_name,
    dpm.dept_no,
    COUNT(dept.emp_no) AS num_employees
FROM employees.dept_emp dept
INNER JOIN employees.departments dpm
    ON dept.dept_no = dpm.dept_no
WHERE dept.to_date > CURRENT_DATE
GROUP BY dpm.dept_no, dpm.dept_name
HAVING COUNT(dept.emp_no) > 15000;

SELECT*
FROM temp_large_departments; 

SELECT 
    dept_name,
    num_employees
FROM temp_large_departments
ORDER BY num_employees DESC;

/* 5. Для менеджера який працює найдовше покажіть його номер, 
відділ, дату прийому на роботу, прізвище*/
SELECT 
    dm.emp_no,
    dpm.dept_name,
    emp.hire_date,
    emp.last_name
FROM employees.dept_manager dm
	INNER JOIN employees.employees emp 
		ON dm.emp_no = emp.emp_no
	INNER JOIN employees.departments dpm 
		ON dm.dept_no = dpm.dept_no
WHERE dm.to_date > CURDATE()
	ORDER BY emp.hire_date ASC
	LIMIT 1;
       
/* 6. Покажіть топ-10 діючих співробітників компанії з найбільшою різницею між їх зарплатою 
і середньою зарплатою в їх відділі.*/
WITH current_salaries 
AS 
(
    SELECT emp_no, 
    salary
    FROM employees.salaries
    WHERE to_date > CURRENT_DATE
),
current_departments 
AS 
(
    SELECT emp_no, 
    dept_no
    FROM employees.dept_emp
    WHERE to_date > CURRENT_DATE
),
department_avg_salary 
AS 
(
    SELECT 
        cd.dept_no,
        ROUND(AVG(cs.salary), 2) AS avg_salary
    FROM current_salaries cs
    INNER JOIN current_departments cd 
    ON cs.emp_no = cd.emp_no
    GROUP BY cd.dept_no
),
employee_with_diff 
AS 
(
    SELECT 
        cs.emp_no,
        emp.first_name,
        emp.last_name,
        cd.dept_no,
        cs.salary,
        das.avg_salary,
        ABS(cs.salary - das.avg_salary) AS salary_diff
    FROM current_salaries cs
	INNER JOIN current_departments cd 
		ON cs.emp_no = cd.emp_no
    INNER JOIN department_avg_salary das 
		ON cd.dept_no = das.dept_no
    INNER JOIN employees.employees emp 
		ON cs.emp_no = emp.emp_no
)

SELECT 
    emp_no,
    first_name,
    last_name,
    dept_no,
    salary,
    avg_salary,
    salary_diff
FROM employee_with_diff
ORDER BY salary_diff DESC
LIMIT 10;

/*7. Для кожного відділу покажіть другого по порядку менеджера. 
Необхідно вивести відділ, прізвище ім’я менеджера, дату прийому на роботу менеджера 
і дату коли він став менеджером відділу*/
WITH all_dates 
AS 
(
    SELECT
        dm.dept_no,
        dm.from_date
    FROM employees.dept_manager dm
    GROUP BY
        dm.dept_no,
        dm.from_date
),
first_two_dates 
AS 
(
    SELECT
        ad1.dept_no,
        MIN(ad1.from_date) AS first_date,
        MIN(ad2.from_date) AS second_date
    FROM all_dates ad1
    INNER JOIN all_dates ad2
        ON ad1.dept_no = ad2.dept_no
        AND ad2.from_date > ad1.from_date
    GROUP BY ad1.dept_no
),
second_managers 
AS 
(
    SELECT
        dm.emp_no,
        dm.dept_no,
        dm.from_date AS manager_start_date
    FROM employees.dept_manager dm
    INNER JOIN first_two_dates ftd
        ON dm.dept_no = ftd.dept_no
        AND dm.from_date = ftd.second_date
)

SELECT
    dep.dept_name,
    emp.last_name,
    emp.first_name,
    emp.hire_date,
    sm.manager_start_date
FROM second_managers sm
INNER JOIN employees.employees emp
    ON sm.emp_no = emp.emp_no
INNER JOIN employees.departments dep
    ON sm.dept_no = dep.dept_no
ORDER BY dep.dept_name;

USE employees;

-- var 2
SELECT 
  dep.dept_name,
  emp.first_name,
  emp.last_name,
  emp.hire_date,
  dm.from_date AS manager_start_date
FROM 
(
  SELECT *,
	ROW_NUMBER() OVER (PARTITION BY dept_no ORDER BY from_date) AS row_numb
	FROM dept_manager
) dm
INNER JOIN employees.employees emp 
ON dm.emp_no = emp.emp_no
INNER JOIN employees.departments dep 
ON dm.dept_no = dep.dept_no
WHERE dm.row_numb = 2;