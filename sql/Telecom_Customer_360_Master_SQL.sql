/*
PROJECT: Telecom Customer 360° Analytics & Retention Intelligence
DATABASE: MySQL 8+
INPUT TABLE: telecom_customer_db.telco_churn_raw
OUTPUT: Clean table + reusable analysis views

HOW TO USE:
1. Open this file in MySQL Workbench.
2. Make sure your connection is open.
3. Execute the entire script (lightning bolt / Execute All).
4. Open the Views section under telecom_customer_db to use the analysis views.
5. To see results, run the final SELECT statements at the bottom.

This script preserves telco_churn_raw and safely rebuilds the clean table/views.
*/

USE telecom_customer_db;

-- =========================================================
-- 1. CREATE / REFRESH CLEAN TABLE
--    Blank TotalCharges values are treated as 0.
--    The raw imported table remains unchanged.
-- =========================================================

DROP TABLE IF EXISTS telco_churn_clean;

CREATE TABLE telco_churn_clean AS
SELECT
    customerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents,
    tenure,
    PhoneService,
    MultipleLines,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,
    CASE
        WHEN TotalCharges IS NULL OR TRIM(TotalCharges) = '' THEN 0.00
        ELSE CAST(TRIM(TotalCharges) AS DECIMAL(10,2))
    END AS TotalCharges,
    Churn
FROM telco_churn_raw;

-- Make TotalCharges a numeric column with two decimal places.
ALTER TABLE telco_churn_clean
MODIFY TotalCharges DECIMAL(10,2) NOT NULL DEFAULT 0.00;

-- Helpful indexes for common analysis filters.
CREATE INDEX idx_churn_clean_churn ON telco_churn_clean (Churn);
CREATE INDEX idx_churn_clean_contract ON telco_churn_clean (Contract);
CREATE INDEX idx_churn_clean_tenure ON telco_churn_clean (tenure);

-- =========================================================
-- 2. CREATE REUSABLE ANALYSIS VIEWS
-- =========================================================

DROP VIEW IF EXISTS vw_churn_overview;
CREATE VIEW vw_churn_overview AS
SELECT
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    SUM(Churn = 'No') AS retained_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2)
        AS monthly_charges_at_risk
FROM telco_churn_clean;

DROP VIEW IF EXISTS vw_churn_by_contract;
CREATE VIEW vw_churn_by_contract AS
SELECT
    Contract,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY Contract;

DROP VIEW IF EXISTS vw_churn_by_tenure_group;
CREATE VIEW vw_churn_by_tenure_group AS
SELECT
    CASE
        WHEN tenure <= 12 THEN '0-12 months'
        WHEN tenure <= 24 THEN '13-24 months'
        WHEN tenure <= 48 THEN '25-48 months'
        ELSE '49+ months'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY
    CASE
        WHEN tenure <= 12 THEN '0-12 months'
        WHEN tenure <= 24 THEN '13-24 months'
        WHEN tenure <= 48 THEN '25-48 months'
        ELSE '49+ months'
    END;

DROP VIEW IF EXISTS vw_churn_by_internet_service;
CREATE VIEW vw_churn_by_internet_service AS
SELECT
    InternetService,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY InternetService;

DROP VIEW IF EXISTS vw_churn_by_payment_method;
CREATE VIEW vw_churn_by_payment_method AS
SELECT
    PaymentMethod,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY PaymentMethod;

DROP VIEW IF EXISTS vw_churn_by_senior_citizen;
CREATE VIEW vw_churn_by_senior_citizen AS
SELECT
    CASE WHEN SeniorCitizen = 1 THEN 'Senior Citizen' ELSE 'Non-Senior Citizen' END
        AS customer_segment,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY SeniorCitizen;

DROP VIEW IF EXISTS vw_churn_by_gender;
CREATE VIEW vw_churn_by_gender AS
SELECT
    gender,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY gender;

DROP VIEW IF EXISTS vw_churn_by_monthly_charge_band;
CREATE VIEW vw_churn_by_monthly_charge_band AS
SELECT
    CASE
        WHEN MonthlyCharges < 35 THEN 'Under $35'
        WHEN MonthlyCharges < 70 THEN '$35-$69.99'
        WHEN MonthlyCharges < 100 THEN '$70-$99.99'
        ELSE '$100 and above'
    END AS monthly_charge_band,
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(100.0 * SUM(Churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn_clean
GROUP BY
    CASE
        WHEN MonthlyCharges < 35 THEN 'Under $35'
        WHEN MonthlyCharges < 70 THEN '$35-$69.99'
        WHEN MonthlyCharges < 100 THEN '$70-$99.99'
        ELSE '$100 and above'
    END;

DROP VIEW IF EXISTS vw_customer_retention_segments;
CREATE VIEW vw_customer_retention_segments AS
SELECT
    customerID,
    gender,
    SeniorCitizen,
    tenure,
    Contract,
    InternetService,
    PaymentMethod,
    MonthlyCharges,
    TotalCharges,
    Churn,
    CASE
        WHEN Churn = 'Yes' AND tenure <= 12 THEN 'High Priority - New Churn'
        WHEN Churn = 'Yes' AND MonthlyCharges >= 80 THEN 'High Priority - High Charges'
        WHEN Churn = 'Yes' THEN 'Churned - Standard'
        WHEN tenure <= 6 AND Contract = 'Month-to-month' THEN 'At-Risk - New Monthly'
        WHEN Contract = 'Month-to-month' THEN 'Monitor - Monthly Contract'
        ELSE 'Retained'
    END AS retention_segment
FROM telco_churn_clean;

-- =========================================================
-- 3. DATA QUALITY SUMMARY
-- =========================================================

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customerID) AS unique_customers,
    SUM(customerID IS NULL OR customerID = '') AS missing_customer_ids,
    SUM(TotalCharges IS NULL) AS missing_total_charges,
    SUM(Churn NOT IN ('Yes','No') OR Churn IS NULL) AS invalid_churn_values
FROM telco_churn_clean;

-- =========================================================
-- 4. KEY BUSINESS RESULTS
-- =========================================================

SELECT * FROM vw_churn_overview;
SELECT * FROM vw_churn_by_contract ORDER BY churn_rate_pct DESC;
SELECT * FROM vw_churn_by_tenure_group;
SELECT * FROM vw_churn_by_internet_service ORDER BY churn_rate_pct DESC;
SELECT * FROM vw_churn_by_payment_method ORDER BY churn_rate_pct DESC;
SELECT * FROM vw_churn_by_senior_citizen ORDER BY churn_rate_pct DESC;
SELECT * FROM vw_churn_by_gender ORDER BY churn_rate_pct DESC;
SELECT * FROM vw_churn_by_monthly_charge_band ORDER BY churn_rate_pct DESC;

-- Customer-level list to support retention targeting.
SELECT *
FROM vw_customer_retention_segments
WHERE retention_segment LIKE 'High Priority%'
   OR retention_segment LIKE 'At-Risk%'
ORDER BY MonthlyCharges DESC
LIMIT 100;

-- =========================================================
-- 5. POWER BI CONNECTION
--    In Power BI: Get Data > MySQL database.
--    Select database telecom_customer_db and import the views
--    beginning with vw_ (or telco_churn_clean).
-- =========================================================
