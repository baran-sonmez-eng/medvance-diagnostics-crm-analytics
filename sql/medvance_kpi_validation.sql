-- ============================================================================
-- MedVance Diagnostics: B2B MedTech CRM & Fleet Analytics
-- SQL KPI Validation Queries & Operational Reporting Views (SQLite)
-- Author: Baran Sönmez
-- Dataset: Synthetic 5-table relational dataset (random.seed(42), n = 179)
-- Snapshot Reference Date: 2026-12-03 | Reporting Currency: EUR
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Won Revenue Breakdown: New Device Sale vs. Maintenance Renewal
--    Expected: New Device Sale = EUR 612,000 (11) | Renewal = EUR 67,000 (7)
-- ----------------------------------------------------------------------------
SELECT
    Type,
    COUNT(*) AS deal_count,
    SUM(Amount) AS won_revenue_eur
FROM Opportunities
WHERE StageName = 'Closed Won'
GROUP BY Type
ORDER BY won_revenue_eur DESC;


-- ----------------------------------------------------------------------------
-- 2. Open Pipeline by Stage
--    Expected Total: EUR 319,400 across 10 open opportunities
-- ----------------------------------------------------------------------------
SELECT
    StageName,
    COUNT(*) AS open_deals,
    SUM(Amount) AS open_pipeline_eur
FROM Opportunities
WHERE StageName NOT IN ('Closed Won', 'Closed Lost')
GROUP BY StageName
ORDER BY open_pipeline_eur DESC;


-- ----------------------------------------------------------------------------
-- 3. Closed-Lost Reasons by Hospital Tier (Commercial Insight #2)
--    Expected: Tier 3 - Clinic has 5/5 Price losses (EUR 177,500)
-- ----------------------------------------------------------------------------
SELECT
    a.Hospital_Tier__c,
    o.Loss_Reason__c,
    COUNT(*) AS lost_deals,
    SUM(o.Amount) AS lost_value_eur
FROM Opportunities o
JOIN Accounts a
    ON o."Account.External_Id__c" = a.External_Id__c
WHERE o.StageName = 'Closed Lost'
GROUP BY a.Hospital_Tier__c, o.Loss_Reason__c
ORDER BY a.Hospital_Tier__c, lost_deals DESC;


-- ----------------------------------------------------------------------------
-- 4. Closed Won Sales Performance by Country (SUM, AVG, MIN, MAX)
-- ----------------------------------------------------------------------------
SELECT
    a.BillingCountry,
    COUNT(*) AS won_deals,
    SUM(o.Amount) AS total_won_eur,
    ROUND(AVG(o.Amount), 0) AS avg_deal_eur,
    MIN(o.Amount) AS min_deal_eur,
    MAX(o.Amount) AS max_deal_eur
FROM Opportunities o
JOIN Accounts a
    ON o."Account.External_Id__c" = a.External_Id__c
WHERE o.StageName = 'Closed Won'
GROUP BY a.BillingCountry
ORDER BY total_won_eur DESC;


-- ----------------------------------------------------------------------------
-- 5. Average Breakdown Downtime by Device Category (Biomedical Insight #4)
--    Expected: Lab Analyzer 37.3h (10), Ultrasound 12.9h (7), Monitor 3.0h (5)
-- ----------------------------------------------------------------------------
SELECT
    ast.Device_Category__c,
    COUNT(*) AS breakdown_count,
    ROUND(AVG(c.Downtime_Hours__c), 1) AS avg_downtime_hours,
    MIN(c.Downtime_Hours__c) AS min_downtime_hours,
    MAX(c.Downtime_Hours__c) AS max_downtime_hours
FROM Cases c
JOIN Assets ast
    ON c."Asset.External_Id__c" = ast.External_Id__c
WHERE c.Type = 'Breakdown Repair'
GROUP BY ast.Device_Category__c
ORDER BY avg_downtime_hours DESC;


-- ----------------------------------------------------------------------------
-- 6. Upcoming 90-Day Renewal Revenue by Device Category (Commercial Insight #3)
--    Expected: 8 active devices | EUR 60,900 total ACV (2026-12-03 to 2027-03-03)
-- ----------------------------------------------------------------------------
SELECT
    Device_Category__c,
    COUNT(*) AS expiring_devices,
    SUM(Annual_Contract_Value__c) AS renewal_acv_eur
FROM Assets
WHERE Status = 'Active'
  AND Warranty_End_Date__c BETWEEN '2026-12-03' AND '2027-03-03'
GROUP BY Device_Category__c
ORDER BY renewal_acv_eur DESC;


-- ============================================================================
-- OPERATIONAL REPORTING VIEWS
-- ============================================================================

-- View 1: Urgent Calibrations Due in Next 30 Days (Expected: 7 active devices)
DROP VIEW IF EXISTS v_urgent_calibrations_30d;

CREATE VIEW v_urgent_calibrations_30d AS
SELECT
    ast.Name AS device_name,
    ast.SerialNumber,
    ast.Device_Category__c,
    a.Name AS hospital_name,
    a.BillingCountry,
    ast.Next_Calibration_Date__c
FROM Assets ast
JOIN Accounts a
    ON ast."Account.External_Id__c" = a.External_Id__c
WHERE ast.Status = 'Active'
  AND ast.Next_Calibration_Date__c BETWEEN '2026-12-03' AND '2027-01-02'
ORDER BY ast.Next_Calibration_Date__c ASC;


-- View 2: Fleet Breakdown Downtime Summary by Device Category
DROP VIEW IF EXISTS v_fleet_downtime_summary;

CREATE VIEW v_fleet_downtime_summary AS
SELECT
    ast.Device_Category__c,
    COUNT(*) AS breakdown_count,
    ROUND(AVG(c.Downtime_Hours__c), 1) AS avg_downtime_hours,
    MIN(c.Downtime_Hours__c) AS min_downtime_hours,
    MAX(c.Downtime_Hours__c) AS max_downtime_hours
FROM Cases c
JOIN Assets ast
    ON c."Asset.External_Id__c" = ast.External_Id__c
WHERE c.Type = 'Breakdown Repair'
GROUP BY ast.Device_Category__c
ORDER BY avg_downtime_hours DESC;


-- Quick View Verification Queries:
-- SELECT * FROM v_urgent_calibrations_30d;
-- SELECT * FROM v_fleet_downtime_summary;
