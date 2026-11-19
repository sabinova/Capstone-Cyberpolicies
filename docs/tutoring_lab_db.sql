-- =====================================================================
-- BrightPath Tutoring Lab - Employee & Access Database
-- Fictional 13-person small business for the SOC / Cybersecurity
-- Policy group project. All names, emails and phone numbers are made up
-- (555-01xx numbers and the reserved .example domain).
--
-- Target: MySQL 8 / TiDB / MariaDB
-- Note: TiDB does not enforce CHECK constraints, so allowed values are
-- enforced with ENUM types and foreign keys instead.
-- =====================================================================

DROP DATABASE IF EXISTS brightpath_tutoring;
CREATE DATABASE brightpath_tutoring;
USE brightpath_tutoring;

-- ---------------------------------------------------------------------
-- 1. DEPARTMENT
-- ---------------------------------------------------------------------
CREATE TABLE department (
    dept_id     INT          PRIMARY KEY,
    dept_name   VARCHAR(50)  NOT NULL UNIQUE,
    description VARCHAR(150)
);

-- ---------------------------------------------------------------------
-- 2. EMPLOYEE
--    supervisor_id is a self-referencing FK (who each person reports to).
-- ---------------------------------------------------------------------
CREATE TABLE employee (
    employee_id    INT          PRIMARY KEY,
    first_name     VARCHAR(40)  NOT NULL,
    last_name      VARCHAR(40)  NOT NULL,
    job_role       VARCHAR(50)  NOT NULL,
    dept_id        INT          NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    hire_date      DATE         NOT NULL,
    access_level   ENUM('Admin','Staff','Tutor')            NOT NULL,
    account_status ENUM('Active','Suspended','Disabled')    NOT NULL DEFAULT 'Active',
    mfa_enabled    BOOLEAN      NOT NULL DEFAULT TRUE,
    supervisor_id  INT          NULL,
    CONSTRAINT fk_emp_dept       FOREIGN KEY (dept_id)       REFERENCES department(dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_emp_supervisor FOREIGN KEY (supervisor_id) REFERENCES employee(employee_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- 3. DEVICE  (assigned device; one primary device per employee)
-- ---------------------------------------------------------------------
CREATE TABLE device (
    device_id            INT          PRIMARY KEY,
    asset_tag            VARCHAR(20)  NOT NULL UNIQUE,
    device_type          ENUM('Laptop','Desktop','Tablet') NOT NULL,
    operating_system     VARCHAR(40)  NOT NULL,
    disk_encrypted       BOOLEAN      NOT NULL DEFAULT TRUE,
    assigned_employee_id INT          NULL UNIQUE,
    CONSTRAINT fk_device_emp FOREIGN KEY (assigned_employee_id) REFERENCES employee(employee_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- 4. SYSTEM  (business systems / data the lab uses)
-- ---------------------------------------------------------------------
CREATE TABLE it_system (
    system_id           INT          PRIMARY KEY,
    system_name         VARCHAR(60)  NOT NULL UNIQUE,
    data_classification ENUM('Public','Internal','Confidential','Restricted') NOT NULL,
    description         VARCHAR(150)
);

-- ---------------------------------------------------------------------
-- 5. EMPLOYEE_SYSTEM_ACCESS  (M:N - which systems/data each person can reach)
-- ---------------------------------------------------------------------
CREATE TABLE employee_system_access (
    employee_id  INT  NOT NULL,
    system_id    INT  NOT NULL,
    permission   ENUM('Read','Write','Admin') NOT NULL,
    granted_date DATE NOT NULL,
    PRIMARY KEY (employee_id, system_id),
    CONSTRAINT fk_esa_emp FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_esa_sys FOREIGN KEY (system_id)   REFERENCES it_system(system_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- 6. WEEKLY_SCHEDULE  (one row per shift)
-- ---------------------------------------------------------------------
CREATE TABLE weekly_schedule (
    schedule_id INT  PRIMARY KEY AUTO_INCREMENT,
    employee_id INT  NOT NULL,
    day_of_week ENUM('Mon','Tue','Wed','Thu','Fri','Sat') NOT NULL,
    start_time  TIME NOT NULL,
    end_time    TIME NOT NULL,
    UNIQUE (employee_id, day_of_week, start_time),
    CONSTRAINT fk_sched_emp FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =====================================================================
-- SEED DATA
-- =====================================================================

INSERT INTO department VALUES
 (10, 'Administration',     'Lab management, front desk, IT and records'),
 (20, 'Math Tutoring',      'Algebra, precalculus, calculus, statistics'),
 (30, 'STEM & CS Tutoring', 'Programming, physics, chemistry'),
 (40, 'Writing Center',     'Essays, research papers, ESL support');

-- Supervisors are inserted before the people who report to them.
INSERT INTO employee VALUES
 -- Administration
 (1001,'Maria',  'Alvarez', 'Lab Director',             10,'malvarez@brightpath-tutoring.example','212-555-0101','2019-08-12','Admin','Active',   TRUE, NULL),
 (1002,'Kevin',  'Osei',    'IT & Systems Administrator',10,'kosei@brightpath-tutoring.example',  '212-555-0102','2021-01-04','Admin','Active',   TRUE, 1001),
 (1003,'Priya',  'Nair',    'Front Desk Coordinator',   10,'pnair@brightpath-tutoring.example',  '212-555-0103','2022-06-20','Staff','Active',   TRUE, 1001),
 -- Lead tutors
 (1004,'Daniel', 'Kim',     'Lead Math Tutor',          20,'dkim@brightpath-tutoring.example',   '212-555-0104','2020-09-01','Staff','Active',   TRUE, 1001),
 (1005,'Aisha',  'Bello',   'Lead STEM & CS Tutor',     30,'abello@brightpath-tutoring.example', '212-555-0105','2021-02-15','Staff','Active',   TRUE, 1001),
 (1006,'Thomas', 'Reyes',   'Writing Center Lead',      40,'treyes@brightpath-tutoring.example', '212-555-0106','2020-01-21','Staff','Active',   TRUE, 1001),
 -- Tutors
 (1007,'Sofia',  'Chen',    'Math Tutor',               20,'schen@brightpath-tutoring.example',  '212-555-0107','2023-01-17','Tutor','Active',   TRUE, 1004),
 (1008,'Marcus', 'Johnson', 'Math Tutor',               20,'mjohnson@brightpath-tutoring.example','212-555-0108','2024-02-05','Tutor','Active',  FALSE,1004),
 (1009,'Lena',   'Petrova', 'Statistics Tutor',         20,'lpetrova@brightpath-tutoring.example','212-555-0109','2024-09-03','Tutor','Active',  TRUE, 1004),
 (1010,'Omar',   'Haddad',  'CS Tutor',                 30,'ohaddad@brightpath-tutoring.example','212-555-0110','2023-08-28','Tutor','Active',   TRUE, 1005),
 (1011,'Grace',  'Mensah',  'Science Tutor',            30,'gmensah@brightpath-tutoring.example','212-555-0111','2025-01-13','Tutor','Active',   TRUE, 1005),
 (1012,'Ethan',  'Brooks',  'Writing Tutor',            40,'ebrooks@brightpath-tutoring.example','212-555-0112','2022-09-06','Tutor','Suspended',FALSE,1006),
 (1013,'Nadia',  'Rahman',  'ESL & Writing Tutor',      40,'nrahman@brightpath-tutoring.example','212-555-0113','2025-08-25','Tutor','Active',   TRUE, 1006);

INSERT INTO device VALUES
 (1,'BP-LT-001','Laptop', 'Windows 11 Pro', TRUE, 1001),
 (2,'BP-LT-002','Laptop', 'Windows 11 Pro', TRUE, 1002),
 (3,'BP-DT-003','Desktop','Windows 11 Pro', TRUE, 1003),
 (4,'BP-LT-004','Laptop', 'Windows 11 Pro', TRUE, 1004),
 (5,'BP-LT-005','Laptop', 'macOS 15',       TRUE, 1005),
 (6,'BP-LT-006','Laptop', 'Windows 11 Pro', TRUE, 1006),
 (7,'BP-TB-007','Tablet', 'iPadOS 18',      TRUE, 1007),
 (8,'BP-DT-008','Desktop','Windows 10 Pro', FALSE,1008),
 (9,'BP-TB-009','Tablet', 'iPadOS 18',      TRUE, 1009),
 (10,'BP-LT-010','Laptop','Ubuntu 24.04',   TRUE, 1010),
 (11,'BP-DT-011','Desktop','Windows 11 Pro',TRUE, 1011),
 (12,'BP-DT-012','Desktop','Windows 10 Pro',FALSE,1012),
 (13,'BP-TB-013','Tablet', 'iPadOS 18',     TRUE, 1013),
 (14,'BP-LT-014','Laptop', 'Windows 11 Pro',TRUE, NULL);   -- spare / unassigned

INSERT INTO it_system VALUES
 (1,'Cloud Email (M365)',          'Internal',     'Staff email and calendars'),
 (2,'Shared File System',          'Internal',     'Lesson plans, worksheets, policies'),
 (3,'Student Records Database',    'Restricted',   'Student contact info, session notes, progress reports'),
 (4,'Scheduling & Booking Portal', 'Confidential', 'Session bookings and tutor availability'),
 (5,'Billing & Payroll',           'Restricted',   'Invoices, payments and staff payroll'),
 (6,'SIEM / Security Logging',     'Restricted',   'Security logs and alerts for the SOC lab'),
 (7,'Public Website CMS',          'Public',       'Marketing site and announcements');

INSERT INTO employee_system_access VALUES
 -- Director
 (1001,1,'Write','2019-08-12'),(1001,2,'Write','2019-08-12'),(1001,3,'Write','2019-08-12'),
 (1001,4,'Admin','2019-08-12'),(1001,5,'Admin','2019-08-12'),(1001,7,'Write','2019-08-12'),
 -- IT admin
 (1002,1,'Admin','2021-01-04'),(1002,2,'Admin','2021-01-04'),(1002,3,'Admin','2021-01-04'),
 (1002,4,'Admin','2021-01-04'),(1002,6,'Admin','2021-01-04'),(1002,7,'Admin','2021-01-04'),
 -- Front desk
 (1003,1,'Write','2022-06-20'),(1003,2,'Read','2022-06-20'),(1003,3,'Write','2022-06-20'),
 (1003,4,'Write','2022-06-20'),(1003,5,'Read','2022-06-20'),
 -- Leads
 (1004,1,'Write','2020-09-01'),(1004,2,'Write','2020-09-01'),(1004,3,'Write','2020-09-01'),(1004,4,'Write','2020-09-01'),
 (1005,1,'Write','2021-02-15'),(1005,2,'Write','2021-02-15'),(1005,3,'Write','2021-02-15'),(1005,4,'Write','2021-02-15'),
 (1006,1,'Write','2020-01-21'),(1006,2,'Write','2020-01-21'),(1006,3,'Write','2020-01-21'),(1006,4,'Write','2020-01-21'),
 -- Tutors (email, files, read student records, read schedule)
 (1007,1,'Write','2023-01-17'),(1007,2,'Read','2023-01-17'),(1007,3,'Read','2023-01-17'),(1007,4,'Read','2023-01-17'),
 (1008,1,'Write','2024-02-05'),(1008,2,'Read','2024-02-05'),(1008,3,'Write','2024-02-05'),(1008,4,'Read','2024-02-05'),
 (1009,1,'Write','2024-09-03'),(1009,2,'Read','2024-09-03'),(1009,3,'Read','2024-09-03'),(1009,4,'Read','2024-09-03'),
 (1010,1,'Write','2023-08-28'),(1010,2,'Read','2023-08-28'),(1010,3,'Read','2023-08-28'),(1010,4,'Read','2023-08-28'),
 (1010,6,'Read','2025-03-10'),
 (1011,1,'Write','2025-01-13'),(1011,2,'Read','2025-01-13'),(1011,3,'Read','2025-01-13'),(1011,4,'Read','2025-01-13'),
 (1012,1,'Write','2022-09-06'),(1012,2,'Read','2022-09-06'),(1012,3,'Read','2022-09-06'),(1012,4,'Read','2022-09-06'),
 (1013,1,'Write','2025-08-25'),(1013,2,'Read','2025-08-25'),(1013,3,'Read','2025-08-25'),(1013,4,'Read','2025-08-25');

INSERT INTO weekly_schedule (employee_id, day_of_week, start_time, end_time) VALUES
 -- Director and admin staff: Mon-Fri
 (1001,'Mon','09:00','17:00'),(1001,'Tue','09:00','17:00'),(1001,'Wed','09:00','17:00'),(1001,'Thu','09:00','17:00'),(1001,'Fri','09:00','15:00'),
 (1002,'Mon','08:00','16:00'),(1002,'Tue','08:00','16:00'),(1002,'Wed','08:00','16:00'),(1002,'Thu','08:00','16:00'),(1002,'Fri','08:00','16:00'),
 (1003,'Mon','10:00','18:00'),(1003,'Tue','10:00','18:00'),(1003,'Wed','10:00','18:00'),(1003,'Thu','10:00','18:00'),(1003,'Sat','10:00','14:00'),
 -- Lead tutors
 (1004,'Mon','12:00','20:00'),(1004,'Wed','12:00','20:00'),(1004,'Thu','12:00','20:00'),
 (1005,'Tue','12:00','20:00'),(1005,'Wed','12:00','20:00'),(1005,'Fri','12:00','18:00'),
 (1006,'Mon','11:00','19:00'),(1006,'Tue','11:00','19:00'),(1006,'Thu','11:00','19:00'),
 -- Tutors
 (1007,'Mon','15:00','20:00'),(1007,'Wed','15:00','20:00'),
 (1008,'Tue','15:00','20:00'),(1008,'Thu','15:00','20:00'),(1008,'Sat','10:00','14:00'),
 (1009,'Mon','14:00','18:00'),(1009,'Fri','13:00','17:00'),
 (1010,'Tue','16:00','20:00'),(1010,'Thu','16:00','20:00'),
 (1011,'Wed','14:00','19:00'),(1011,'Sat','10:00','14:00'),
 (1012,'Mon','15:00','19:00'),(1012,'Thu','15:00','19:00'),
 (1013,'Tue','14:00','18:00'),(1013,'Fri','14:00','18:00');

-- =====================================================================
-- SAMPLE QUERIES (useful for the risk assessment / SOC deliverables)
-- =====================================================================

-- Q1. Staff directory with supervisor names
SELECT e.employee_id,
       CONCAT(e.first_name,' ',e.last_name)  AS employee,
       e.job_role, d.dept_name, e.access_level,
       CONCAT(s.first_name,' ',s.last_name)  AS supervisor
FROM employee e
JOIN department d   ON d.dept_id = e.dept_id
LEFT JOIN employee s ON s.employee_id = e.supervisor_id
ORDER BY d.dept_id, e.employee_id;

-- Q2. Security risk: accounts without MFA, or on unencrypted devices
SELECT CONCAT(e.first_name,' ',e.last_name) AS employee, e.account_status,
       e.mfa_enabled, dv.asset_tag, dv.operating_system, dv.disk_encrypted
FROM employee e
LEFT JOIN device dv ON dv.assigned_employee_id = e.employee_id
WHERE e.mfa_enabled = FALSE OR dv.disk_encrypted = FALSE;

-- Q3. Who can reach Restricted data, and with what permission
SELECT s.system_name, CONCAT(e.first_name,' ',e.last_name) AS employee,
       e.access_level, a.permission
FROM employee_system_access a
JOIN employee  e ON e.employee_id = a.employee_id
JOIN it_system s ON s.system_id  = a.system_id
WHERE s.data_classification = 'Restricted'
ORDER BY s.system_name, a.permission;

-- Q4. Least-privilege violations: tutors with Write/Admin on Restricted
--     systems, or any access to the SIEM
SELECT CONCAT(e.first_name,' ',e.last_name) AS employee, s.system_name, a.permission
FROM employee_system_access a
JOIN employee  e ON e.employee_id = a.employee_id
JOIN it_system s ON s.system_id  = a.system_id
WHERE e.access_level = 'Tutor'
  AND (    (s.data_classification = 'Restricted' AND a.permission IN ('Write','Admin'))
        OR s.system_name LIKE 'SIEM%');

-- Q5. Suspended/disabled accounts that still have system access
SELECT CONCAT(e.first_name,' ',e.last_name) AS employee, e.account_status,
       COUNT(a.system_id) AS systems_still_accessible
FROM employee e
JOIN employee_system_access a ON a.employee_id = e.employee_id
WHERE e.account_status <> 'Active'
GROUP BY e.employee_id, e.first_name, e.last_name, e.account_status;

-- Q6. Weekly hours per employee
SELECT CONCAT(e.first_name,' ',e.last_name) AS employee,
       ROUND(SUM(TIME_TO_SEC(TIMEDIFF(w.end_time, w.start_time)))/3600, 1) AS weekly_hours
FROM weekly_schedule w
JOIN employee e ON e.employee_id = w.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY weekly_hours DESC;

-- Q7. Who is on shift Saturday (who to contact during a weekend incident)
SELECT w.day_of_week, w.start_time, w.end_time,
       CONCAT(e.first_name,' ',e.last_name) AS employee, e.job_role, e.phone
FROM weekly_schedule w
JOIN employee e ON e.employee_id = w.employee_id
WHERE w.day_of_week = 'Sat'
ORDER BY w.start_time;
