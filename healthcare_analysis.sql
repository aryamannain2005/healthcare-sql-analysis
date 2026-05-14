-- ============================================================
-- Healthcare Dataset - SQL Analysis Project
-- Author  : Aryaman Nain
-- Dataset : 55,500 patient records (healthcare_dataset.csv)
-- Skills  : DDL, DML, Aggregations, JOINs, Subqueries,
--           Window Functions, CASE, Date Functions
-- ============================================================


-- ============================================================
-- 1. CREATE TABLE
-- ============================================================

CREATE TABLE healthcare (
    patient_name       VARCHAR(100),
    age                INT,
    gender             VARCHAR(10),
    blood_type         VARCHAR(5),
    medical_condition  VARCHAR(100),
    date_of_admission  DATE,
    doctor             VARCHAR(100),
    hospital           VARCHAR(150),
    insurance_provider VARCHAR(100),
    billing_amount     DECIMAL(12, 2),
    room_number        INT,
    admission_type     VARCHAR(50),
    discharge_date     DATE,
    medication         VARCHAR(100),
    test_results       VARCHAR(50)
);


-- ============================================================
-- 2. BASIC EXPLORATION
-- ============================================================

-- Total number of patient records
SELECT COUNT(*) AS total_patients FROM healthcare;

-- First 10 records
SELECT * FROM healthcare LIMIT 10;

-- All unique medical conditions
SELECT DISTINCT medical_condition FROM healthcare;

-- All unique admission types
SELECT DISTINCT admission_type FROM healthcare;


-- ============================================================
-- 3. AGGREGATIONS & GROUP BY
-- ============================================================

-- Count of patients per medical condition
SELECT medical_condition, COUNT(*) AS patient_count
FROM healthcare
GROUP BY medical_condition
ORDER BY patient_count DESC;

-- Average billing amount per medical condition
SELECT medical_condition, 
       ROUND(AVG(billing_amount), 2) AS avg_billing
FROM healthcare
GROUP BY medical_condition
ORDER BY avg_billing DESC;

-- Total billing amount by insurance provider
SELECT insurance_provider, 
       ROUND(SUM(billing_amount), 2) AS total_billed
FROM healthcare
GROUP BY insurance_provider
ORDER BY total_billed DESC;

-- Patient count by gender
SELECT gender, COUNT(*) AS count
FROM healthcare
GROUP BY gender;

-- Number of patients per blood type
SELECT blood_type, COUNT(*) AS count
FROM healthcare
GROUP BY blood_type
ORDER BY count DESC;


-- ============================================================
-- 4. FILTERING WITH WHERE & HAVING
-- ============================================================

-- All Cancer patients with billing > 30000
SELECT patient_name, age, billing_amount
FROM healthcare
WHERE medical_condition = 'Cancer'
  AND billing_amount > 30000
ORDER BY billing_amount DESC;

-- Emergency admissions only
SELECT patient_name, medical_condition, hospital, billing_amount
FROM healthcare
WHERE admission_type = 'Emergency'
ORDER BY billing_amount DESC
LIMIT 20;

-- Doctors who handled more than 50 patients
SELECT doctor, COUNT(*) AS patient_count
FROM healthcare
GROUP BY doctor
HAVING COUNT(*) > 50
ORDER BY patient_count DESC;

-- Medications prescribed more than 5000 times
SELECT medication, COUNT(*) AS times_prescribed
FROM healthcare
GROUP BY medication
HAVING COUNT(*) > 5000
ORDER BY times_prescribed DESC;


-- ============================================================
-- 5. DATE FUNCTIONS
-- ============================================================

-- Length of hospital stay (days) for each patient
SELECT patient_name, 
       date_of_admission, 
       discharge_date,
       DATEDIFF(discharge_date, date_of_admission) AS stay_days
FROM healthcare
ORDER BY stay_days DESC
LIMIT 20;

-- Average hospital stay per admission type
SELECT admission_type,
       ROUND(AVG(DATEDIFF(discharge_date, date_of_admission)), 1) AS avg_stay_days
FROM healthcare
GROUP BY admission_type;

-- Number of admissions per year
SELECT YEAR(date_of_admission) AS year, COUNT(*) AS admissions
FROM healthcare
GROUP BY YEAR(date_of_admission)
ORDER BY year;

-- Month with highest admissions
SELECT MONTH(date_of_admission) AS month, COUNT(*) AS admissions
FROM healthcare
GROUP BY MONTH(date_of_admission)
ORDER BY admissions DESC
LIMIT 3;


-- ============================================================
-- 6. CASE STATEMENTS
-- ============================================================

-- Categorize patients by age group
SELECT patient_name, age,
       CASE
           WHEN age < 18 THEN 'Minor'
           WHEN age BETWEEN 18 AND 35 THEN 'Young Adult'
           WHEN age BETWEEN 36 AND 60 THEN 'Middle Aged'
           ELSE 'Senior'
       END AS age_group
FROM healthcare
LIMIT 20;

-- Categorize billing as Low / Medium / High
SELECT patient_name, billing_amount,
       CASE
           WHEN billing_amount < 15000 THEN 'Low'
           WHEN billing_amount BETWEEN 15000 AND 35000 THEN 'Medium'
           ELSE 'High'
       END AS billing_category
FROM healthcare
ORDER BY billing_amount DESC
LIMIT 20;

-- Flag test results as actionable or not
SELECT patient_name, test_results,
       CASE
           WHEN test_results = 'Abnormal' THEN 'Action Required'
           WHEN test_results = 'Inconclusive' THEN 'Retest Needed'
           ELSE 'All Clear'
       END AS result_status
FROM healthcare
LIMIT 20;


-- ============================================================
-- 7. SUBQUERIES
-- ============================================================

-- Patients billed above the overall average
SELECT patient_name, medical_condition, billing_amount
FROM healthcare
WHERE billing_amount > (SELECT AVG(billing_amount) FROM healthcare)
ORDER BY billing_amount DESC
LIMIT 20;

-- Most common medical condition per gender
SELECT gender, medical_condition, cnt
FROM (
    SELECT gender, medical_condition, COUNT(*) AS cnt,
           RANK() OVER (PARTITION BY gender ORDER BY COUNT(*) DESC) AS rnk
    FROM healthcare
    GROUP BY gender, medical_condition
) ranked
WHERE rnk = 1;

-- Hospital with highest average billing
SELECT hospital, ROUND(AVG(billing_amount), 2) AS avg_bill
FROM healthcare
GROUP BY hospital
ORDER BY avg_bill DESC
LIMIT 5;


-- ============================================================
-- 8. WINDOW FUNCTIONS
-- ============================================================

-- Rank patients within each medical condition by billing (highest first)
SELECT patient_name, medical_condition, billing_amount,
       RANK() OVER (PARTITION BY medical_condition ORDER BY billing_amount DESC) AS billing_rank
FROM healthcare
LIMIT 30;

-- Running total of billing amount ordered by admission date
SELECT patient_name, date_of_admission, billing_amount,
       SUM(billing_amount) OVER (ORDER BY date_of_admission) AS running_total
FROM healthcare
LIMIT 20;

-- Average billing per doctor compared to overall average
SELECT doctor, 
       ROUND(AVG(billing_amount), 2) AS doctor_avg,
       ROUND(AVG(AVG(billing_amount)) OVER (), 2) AS overall_avg
FROM healthcare
GROUP BY doctor
ORDER BY doctor_avg DESC
LIMIT 15;


-- ============================================================
-- 9. ANALYTICAL QUERIES (Business Insights)
-- ============================================================

-- Top 5 most expensive hospitals by average billing
SELECT hospital, ROUND(AVG(billing_amount), 2) AS avg_billing
FROM healthcare
GROUP BY hospital
ORDER BY avg_billing DESC
LIMIT 5;

-- Which medication is used most for Cancer patients?
SELECT medication, COUNT(*) AS usage_count
FROM healthcare
WHERE medical_condition = 'Cancer'
GROUP BY medication
ORDER BY usage_count DESC
LIMIT 3;

-- Abnormal test results by medical condition
SELECT medical_condition, COUNT(*) AS abnormal_count
FROM healthcare
WHERE test_results = 'Abnormal'
GROUP BY medical_condition
ORDER BY abnormal_count DESC;

-- Gender-wise average billing per condition
SELECT gender, medical_condition, 
       ROUND(AVG(billing_amount), 2) AS avg_billing
FROM healthcare
GROUP BY gender, medical_condition
ORDER BY gender, avg_billing DESC;

-- Patients who stayed more than 20 days (long-term care)
SELECT patient_name, medical_condition, admission_type,
       DATEDIFF(discharge_date, date_of_admission) AS stay_days
FROM healthcare
WHERE DATEDIFF(discharge_date, date_of_admission) > 20
ORDER BY stay_days DESC;


-- ============================================================
-- END OF PROJECT
-- ============================================================
