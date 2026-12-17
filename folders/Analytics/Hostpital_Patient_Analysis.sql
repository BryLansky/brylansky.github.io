
CREATE DATABASE IF NOT EXISTS beginner_hospital;
USE beginner_hospital;

CREATE TABLE admissions (
    admission_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10) NOT NULL,
    admission_date DATE NOT NULL,
    department VARCHAR(50) NOT NULL,
    visit_type VARCHAR(20) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    total_bill DECIMAL(10,2) NOT NULL
);

SELECT * FROM admissions;

SELECT admission_id, patient_id, department, total_bill
FROM admissions;

SELECT *
FROM admissions
WHERE total_bill > 10000;

-- 4. Sort bills from highest to lowest
SELECT admission_id, department, total_bill
FROM admissions
ORDER BY total_bill DESC;

-- 5. Count total admissions and unique patients
SELECT
    COUNT(*) AS total_admissions,
    COUNT(DISTINCT patient_id) AS unique_patients
FROM admissions;

-- 6. Calculate the average, highest, and lowest bill
SELECT
    ROUND(AVG(total_bill), 2) AS average_bill,
    MAX(total_bill) AS highest_bill,
    MIN(total_bill) AS lowest_bill
FROM admissions;

-- 7. Count admissions by department
SELECT
    department,
    COUNT(*) AS total_admissions
FROM admissions
GROUP BY department
ORDER BY total_admissions DESC;

SELECT
    department,
    SUM(total_bill) AS total_billing
FROM admissions
GROUP BY department
ORDER BY total_billing DESC;

SELECT
    payment_status,
    COUNT(*) AS admission_count
FROM admissions
GROUP BY payment_status
ORDER BY admission_count DESC;

SELECT *
FROM admissions
WHERE payment_status = 'Paid';


CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL
);

INSERT INTO departments (department_id, department_name) VALUES
(1, 'Internal Medicine'),
(2, 'Pediatrics'),
(3, 'Surgery'),
(4, 'Cardiology'),
(5, 'Obstetrics');

SELECT
    a.admission_id,
    a.patient_id,
    d.department_name,
    a.total_bill
FROM admissions AS a
INNER JOIN departments AS d
    ON a.department = d.department_name;
