/***************************************************************************************
 Project: Clinical Quality and Claims Performance Monitoring for Healthcare Operations
 Candidate: Tejaswini Bollikonda
 Code Type: SQL Analytical Code Sample

 Purpose:
 This SQL script builds an end-to-end healthcare quality and claims monitoring analysis.
 It creates healthcare claims, member, and provider tables, performs data quality checks,
 joins the datasets, builds analytical flags, creates KPI outputs, adds readmission
 analysis, benchmarks providers against network averages, and creates a quality
 improvement score model.

 This is a self-contained analytical SQL sample using synthetic data only.
***************************************************************************************/


/* ============================================================
   SECTION 1: CLEAN UP OLD TABLES
   ============================================================ */

DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS providers;
DROP TABLE IF EXISTS claims_prepared;
DROP TABLE IF EXISTS data_quality_summary;
DROP TABLE IF EXISTS monthly_quality_summary;
DROP TABLE IF EXISTS provider_quality_summary;
DROP TABLE IF EXISTS diagnosis_quality_summary;
DROP TABLE IF EXISTS improvement_opportunities;
DROP TABLE IF EXISTS readmission_analysis;
DROP TABLE IF EXISTS provider_benchmarking;
DROP TABLE IF EXISTS provider_quality_score_model;


/* ============================================================
   SECTION 2: CREATE SOURCE TABLES
   ============================================================ */

CREATE TABLE members (
    member_id TEXT PRIMARY KEY,
    age INTEGER,
    gender TEXT,
    eligibility_status TEXT
);

CREATE TABLE providers (
    provider_id TEXT PRIMARY KEY,
    provider_name TEXT,
    provider_region TEXT,
    provider_type TEXT
);

CREATE TABLE claims (
    claim_id TEXT PRIMARY KEY,
    member_id TEXT,
    provider_id TEXT,
    service_date TEXT,
    discharge_date TEXT,
    claim_status TEXT,
    claim_type TEXT,
    diagnosis_group TEXT,
    billed_amount REAL,
    paid_amount REAL,
    readmission_flag INTEGER,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (provider_id) REFERENCES providers(provider_id)
);


/* ============================================================
   SECTION 3: INSERT SYNTHETIC HEALTHCARE DATA
   In real work, these tables would come from claims systems,
   encounter systems, eligibility systems, provider reference
   tables, or a data warehouse.
   ============================================================ */

INSERT INTO members VALUES
('M001',72,'F','Active'),
('M002',45,'M','Active'),
('M003',67,'F','Active'),
('M004',51,'M','Active'),
('M005',34,'F','Inactive'),
('M006',80,'F','Active'),
('M007',59,'M','Active'),
('M008',41,'F','Inactive'),
('M009',63,'M','Active'),
('M010',77,'F','Active'),
('M011',29,'M','Active'),
('M012',55,'F','Active'),
('M013',69,'M','Active'),
('M014',46,'F','Active'),
('M015',73,'M','Inactive'),
('M016',38,'F','Active'),
('M017',62,'M','Active'),
('M018',57,'F','Active'),
('M019',49,'M','Active'),
('M020',84,'F','Active');

INSERT INTO providers VALUES
('P001','Northside Medical Center','North','Hospital'),
('P002','Central Ortho Clinic','Central','Clinic'),
('P003','Community Health Group','South','Clinic'),
('P004','Metro Emergency Care','Central','Emergency Center'),
('P005','Westview Hospital','West','Hospital'),
('P006','Regional Heart Institute','Central','Specialty Center');

INSERT INTO claims VALUES
('C1001','M001','P001','2025-01-05','2025-01-09','Approved','Inpatient','Cardiology',18500,14800,0),
('C1002','M002','P002','2025-01-07','2025-01-07','Denied','Outpatient','Orthopedic',950,0,0),
('C1003','M003','P001','2025-01-10','2025-01-14','Approved','Inpatient','Cardiology',22000,17600,1),
('C1004','M004','P003','2025-01-12','2025-01-12','Approved','Outpatient','Primary Care',620,500,0),
('C1005','M005','P004','2025-01-15','2025-01-15','Denied','Emergency','Respiratory',4800,0,0),
('C1006','M006','P005','2025-01-19','2025-01-24','Approved','Inpatient','Neurology',27500,21900,1),
('C1007','M007','P006','2025-01-23','2025-01-23','Approved','Specialty','Cardiology',7200,5800,0),
('C1008','M008','P003','2025-01-26','2025-01-26','Denied','Outpatient','Primary Care',700,0,0),

('C1009','M009','P004','2025-02-02','2025-02-02','Approved','Emergency','Respiratory',5600,4300,0),
('C1010','M010','P001','2025-02-05','2025-02-11','Approved','Inpatient','Cardiology',31000,24600,1),
('C1011','M011','P002','2025-02-09','2025-02-09','Approved','Outpatient','Orthopedic',1100,850,0),
('C1012','M012','P006','2025-02-13','2025-02-13','Denied','Specialty','Cardiology',8400,0,0),
('C1013','M013','P005','2025-02-17','2025-02-21','Approved','Inpatient','Neurology',24000,19250,0),
('C1014','M014','P003','2025-02-20','2025-02-20','Approved','Outpatient','Diabetes',880,710,0),
('C1015','M015','P004','2025-02-22','2025-02-22','Denied','Emergency','Respiratory',6100,0,0),
('C1016','M016','P002','2025-02-27','2025-02-27','Approved','Outpatient','Orthopedic',1250,975,0),

('C1017','M017','P001','2025-03-03','2025-03-07','Approved','Inpatient','Cardiology',19500,15100,0),
('C1018','M018','P003','2025-03-07','2025-03-07','Approved','Outpatient','Primary Care',540,430,0),
('C1019','M019','P006','2025-03-11','2025-03-11','Approved','Specialty','Cardiology',9100,7000,0),
('C1020','M020','P005','2025-03-15','2025-03-20','Approved','Inpatient','Neurology',28500,23000,1),
('C1021','M002','P002','2025-03-18','2025-03-18','Denied','Outpatient','Orthopedic',1300,0,0),
('C1022','M005','P004','2025-03-21','2025-03-21','Denied','Emergency','Respiratory',6900,0,0),
('C1023','M007','P006','2025-03-25','2025-03-25','Approved','Specialty','Cardiology',7600,6100,0),
('C1024','M014','P003','2025-03-29','2025-03-29','Approved','Outpatient','Diabetes',940,760,0),

('C1025','M001','P001','2025-04-02','2025-04-05','Approved','Inpatient','Cardiology',20500,16200,1),
('C1026','M006','P005','2025-04-06','2025-04-12','Approved','Inpatient','Neurology',33000,26750,0),
('C1027','M011','P002','2025-04-10','2025-04-10','Approved','Outpatient','Orthopedic',980,790,0),
('C1028','M012','P006','2025-04-14','2025-04-14','Denied','Specialty','Cardiology',8700,0,0),
('C1029','M008','P003','2025-04-17','2025-04-17','Denied','Outpatient','Primary Care',760,0,0),
('C1030','M009','P004','2025-04-20','2025-04-20','Approved','Emergency','Respiratory',5300,4200,0),
('C1031','M016','P002','2025-04-25','2025-04-25','Approved','Outpatient','Orthopedic',1180,900,0),
('C1032','M018','P003','2025-04-28','2025-04-28','Approved','Outpatient','Primary Care',610,490,0);


/* ============================================================
   SECTION 4: DATA QUALITY CHECKS
   ============================================================ */

CREATE TABLE data_quality_summary AS
SELECT
    COUNT(*) AS total_claim_rows,
    COUNT(DISTINCT claim_id) AS unique_claim_count,
    COUNT(DISTINCT member_id) AS unique_member_count,
    COUNT(DISTINCT provider_id) AS unique_provider_count,
    SUM(CASE WHEN claim_id IS NULL OR claim_id = '' THEN 1 ELSE 0 END) AS missing_claim_id_count,
    SUM(CASE WHEN member_id IS NULL OR member_id = '' THEN 1 ELSE 0 END) AS missing_member_id_count,
    SUM(CASE WHEN provider_id IS NULL OR provider_id = '' THEN 1 ELSE 0 END) AS missing_provider_id_count,
    SUM(CASE WHEN service_date IS NULL OR service_date = '' THEN 1 ELSE 0 END) AS missing_service_date_count,
    SUM(CASE WHEN billed_amount < 0 THEN 1 ELSE 0 END) AS negative_billed_amount_count,
    SUM(CASE WHEN paid_amount < 0 THEN 1 ELSE 0 END) AS negative_paid_amount_count,
    ROUND(SUM(billed_amount), 2) AS total_billed_amount,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount
FROM claims;


/* ============================================================
   SECTION 5: PREPARE ANALYTICAL CLAIMS TABLE
   ============================================================ */

CREATE TABLE claims_prepared AS
SELECT
    c.claim_id,
    c.member_id,
    c.provider_id,
    p.provider_name,
    p.provider_region,
    p.provider_type,
    m.age,
    m.gender,
    m.eligibility_status,
    CASE
        WHEN m.age < 40 THEN 'Under 40'
        WHEN m.age BETWEEN 40 AND 64 THEN '40-64'
        ELSE '65+'
    END AS age_group,
    c.service_date,
    c.discharge_date,
    SUBSTR(c.service_date, 1, 7) AS service_month,
    c.claim_status,
    c.claim_type,
    c.diagnosis_group,
    c.billed_amount,
    c.paid_amount,
    c.readmission_flag,

    CASE WHEN c.claim_status = 'Approved' THEN 1 ELSE 0 END AS approved_flag,
    CASE WHEN c.claim_status = 'Denied' THEN 1 ELSE 0 END AS denied_flag,
    CASE WHEN c.paid_amount >= 15000 THEN 1 ELSE 0 END AS high_cost_claim_flag,
    CASE WHEN m.eligibility_status = 'Inactive' THEN 1 ELSE 0 END AS eligibility_issue_flag,

    CASE
        WHEN c.claim_type = 'Inpatient'
        THEN JULIANDAY(c.discharge_date) - JULIANDAY(c.service_date)
        ELSE 0
    END AS length_of_stay_days

FROM claims c
LEFT JOIN members m
    ON c.member_id = m.member_id
LEFT JOIN providers p
    ON c.provider_id = p.provider_id;


/* ============================================================
   SECTION 6: MONTHLY QUALITY AND CLAIMS KPI SUMMARY
   ============================================================ */

CREATE TABLE monthly_quality_summary AS
SELECT
    service_month,
    COUNT(DISTINCT claim_id) AS total_claims,
    COUNT(DISTINCT member_id) AS total_members,
    SUM(approved_flag) AS approved_claims,
    SUM(denied_flag) AS denied_claims,
    ROUND(100.0 * SUM(approved_flag) / COUNT(DISTINCT claim_id), 2) AS approval_rate_pct,
    ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS denial_rate_pct,
    SUM(readmission_flag) AS readmission_count,
    ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS readmission_rate_pct,
    SUM(high_cost_claim_flag) AS high_cost_claim_count,
    SUM(eligibility_issue_flag) AS eligibility_issue_count,
    ROUND(AVG(paid_amount), 2) AS avg_paid_amount,
    ROUND(SUM(billed_amount), 2) AS total_billed_amount,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount
FROM claims_prepared
GROUP BY service_month
ORDER BY service_month;


/* ============================================================
   SECTION 7: PROVIDER-LEVEL PERFORMANCE SUMMARY
   ============================================================ */

CREATE TABLE provider_quality_summary AS
SELECT
    provider_id,
    provider_name,
    provider_region,
    provider_type,
    COUNT(DISTINCT claim_id) AS total_claims,
    COUNT(DISTINCT member_id) AS total_members,
    SUM(approved_flag) AS approved_claims,
    SUM(denied_flag) AS denied_claims,
    ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS denial_rate_pct,
    SUM(readmission_flag) AS readmission_count,
    ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS readmission_rate_pct,
    SUM(high_cost_claim_flag) AS high_cost_claim_count,
    SUM(eligibility_issue_flag) AS eligibility_issue_count,
    ROUND(AVG(paid_amount), 2) AS avg_paid_amount,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount
FROM claims_prepared
GROUP BY provider_id, provider_name, provider_region, provider_type
ORDER BY denial_rate_pct DESC, readmission_rate_pct DESC;


/* ============================================================
   SECTION 8: DIAGNOSIS-LEVEL SUMMARY
   ============================================================ */

CREATE TABLE diagnosis_quality_summary AS
SELECT
    diagnosis_group,
    COUNT(DISTINCT claim_id) AS total_claims,
    SUM(denied_flag) AS denied_claims,
    ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS denial_rate_pct,
    SUM(readmission_flag) AS readmission_count,
    ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS readmission_rate_pct,
    SUM(high_cost_claim_flag) AS high_cost_claim_count,
    ROUND(AVG(paid_amount), 2) AS avg_paid_amount,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount
FROM claims_prepared
GROUP BY diagnosis_group
ORDER BY denial_rate_pct DESC, total_paid_amount DESC;


/* ============================================================
   SECTION 9: IMPROVEMENT OPPORTUNITY TABLE
   ============================================================ */

CREATE TABLE improvement_opportunities AS
SELECT
    claim_id,
    member_id,
    provider_id,
    provider_name,
    provider_region,
    service_date,
    claim_status,
    claim_type,
    diagnosis_group,
    billed_amount,
    paid_amount,
    readmission_flag,
    high_cost_claim_flag,
    eligibility_issue_flag,
    CASE
        WHEN denied_flag = 1 THEN 'Denied Claim'
        WHEN readmission_flag = 1 THEN 'Readmission'
        WHEN high_cost_claim_flag = 1 THEN 'High Cost Claim'
        WHEN eligibility_issue_flag = 1 THEN 'Eligibility Issue'
        ELSE 'No Major Flag'
    END AS opportunity_reason
FROM claims_prepared
WHERE denied_flag = 1
   OR readmission_flag = 1
   OR high_cost_claim_flag = 1
   OR eligibility_issue_flag = 1
ORDER BY provider_region, provider_name, service_date;


/* ============================================================
   SECTION 10: READMISSION ANALYSIS
   This section looks at readmission patterns by age group,
   claim type, diagnosis group, and provider type.
   ============================================================ */

CREATE TABLE readmission_analysis AS
SELECT
    age_group,
    claim_type,
    diagnosis_group,
    provider_type,
    COUNT(DISTINCT claim_id) AS total_claims,
    SUM(readmission_flag) AS readmission_count,
    ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS readmission_rate_pct,
    ROUND(AVG(length_of_stay_days), 2) AS avg_length_of_stay_days,
    ROUND(AVG(paid_amount), 2) AS avg_paid_amount
FROM claims_prepared
GROUP BY age_group, claim_type, diagnosis_group, provider_type
HAVING COUNT(DISTINCT claim_id) > 0
ORDER BY readmission_rate_pct DESC, avg_paid_amount DESC;


/* ============================================================
   SECTION 11: PROVIDER BENCHMARKING
   This compares each provider against overall network averages.
   Positive variance means provider rate is above network average.
   ============================================================ */

CREATE TABLE provider_benchmarking AS
WITH network_average AS (
    SELECT
        ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS network_denial_rate_pct,
        ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS network_readmission_rate_pct,
        ROUND(100.0 * SUM(high_cost_claim_flag) / COUNT(DISTINCT claim_id), 2) AS network_high_cost_rate_pct,
        ROUND(100.0 * SUM(eligibility_issue_flag) / COUNT(DISTINCT claim_id), 2) AS network_eligibility_issue_rate_pct,
        ROUND(AVG(paid_amount), 2) AS network_avg_paid_amount
    FROM claims_prepared
),
provider_rates AS (
    SELECT
        provider_id,
        provider_name,
        provider_region,
        provider_type,
        COUNT(DISTINCT claim_id) AS total_claims,
        ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS provider_denial_rate_pct,
        ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS provider_readmission_rate_pct,
        ROUND(100.0 * SUM(high_cost_claim_flag) / COUNT(DISTINCT claim_id), 2) AS provider_high_cost_rate_pct,
        ROUND(100.0 * SUM(eligibility_issue_flag) / COUNT(DISTINCT claim_id), 2) AS provider_eligibility_issue_rate_pct,
        ROUND(AVG(paid_amount), 2) AS provider_avg_paid_amount
    FROM claims_prepared
    GROUP BY provider_id, provider_name, provider_region, provider_type
)
SELECT
    p.provider_id,
    p.provider_name,
    p.provider_region,
    p.provider_type,
    p.total_claims,

    p.provider_denial_rate_pct,
    n.network_denial_rate_pct,
    ROUND(p.provider_denial_rate_pct - n.network_denial_rate_pct, 2) AS denial_rate_variance_pct,

    p.provider_readmission_rate_pct,
    n.network_readmission_rate_pct,
    ROUND(p.provider_readmission_rate_pct - n.network_readmission_rate_pct, 2) AS readmission_rate_variance_pct,

    p.provider_high_cost_rate_pct,
    n.network_high_cost_rate_pct,
    ROUND(p.provider_high_cost_rate_pct - n.network_high_cost_rate_pct, 2) AS high_cost_rate_variance_pct,

    p.provider_eligibility_issue_rate_pct,
    n.network_eligibility_issue_rate_pct,
    ROUND(p.provider_eligibility_issue_rate_pct - n.network_eligibility_issue_rate_pct, 2) AS eligibility_issue_rate_variance_pct,

    p.provider_avg_paid_amount,
    n.network_avg_paid_amount,
    ROUND(p.provider_avg_paid_amount - n.network_avg_paid_amount, 2) AS avg_paid_variance_amount

FROM provider_rates p
CROSS JOIN network_average n
ORDER BY denial_rate_variance_pct DESC, readmission_rate_variance_pct DESC;


/* ============================================================
   SECTION 12: QUALITY SCORE MODEL
   This creates a simple prioritization score for provider review.

   Score logic:
   - 35% denial rate
   - 30% readmission rate
   - 20% high-cost claim rate
   - 15% eligibility issue rate

   Higher score means higher priority for quality review.
   ============================================================ */

CREATE TABLE provider_quality_score_model AS
WITH provider_metrics AS (
    SELECT
        provider_id,
        provider_name,
        provider_region,
        provider_type,
        COUNT(DISTINCT claim_id) AS total_claims,

        ROUND(100.0 * SUM(denied_flag) / COUNT(DISTINCT claim_id), 2) AS denial_rate_pct,
        ROUND(100.0 * SUM(readmission_flag) / COUNT(DISTINCT claim_id), 2) AS readmission_rate_pct,
        ROUND(100.0 * SUM(high_cost_claim_flag) / COUNT(DISTINCT claim_id), 2) AS high_cost_rate_pct,
        ROUND(100.0 * SUM(eligibility_issue_flag) / COUNT(DISTINCT claim_id), 2) AS eligibility_issue_rate_pct,
        ROUND(AVG(paid_amount), 2) AS avg_paid_amount
    FROM claims_prepared
    GROUP BY provider_id, provider_name, provider_region, provider_type
)
SELECT
    provider_id,
    provider_name,
    provider_region,
    provider_type,
    total_claims,

    denial_rate_pct,
    readmission_rate_pct,
    high_cost_rate_pct,
    eligibility_issue_rate_pct,
    avg_paid_amount,

    ROUND(
        (denial_rate_pct * 0.35) +
        (readmission_rate_pct * 0.30) +
        (high_cost_rate_pct * 0.20) +
        (eligibility_issue_rate_pct * 0.15),
        2
    ) AS quality_review_priority_score,

    CASE
        WHEN ROUND(
            (denial_rate_pct * 0.35) +
            (readmission_rate_pct * 0.30) +
            (high_cost_rate_pct * 0.20) +
            (eligibility_issue_rate_pct * 0.15),
            2
        ) >= 30 THEN 'High Priority'
        WHEN ROUND(
            (denial_rate_pct * 0.35) +
            (readmission_rate_pct * 0.30) +
            (high_cost_rate_pct * 0.20) +
            (eligibility_issue_rate_pct * 0.15),
            2
        ) >= 15 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END AS review_priority_level

FROM provider_metrics
ORDER BY quality_review_priority_score DESC;


/* ============================================================
   SECTION 13: FINAL SELECT STATEMENTS FOR OUTPUT SCREENSHOTS
   Run each output query separately in VS Code.
   ============================================================ */

SELECT * FROM data_quality_summary;

SELECT * FROM monthly_quality_summary;

SELECT * FROM provider_quality_summary;

SELECT * FROM diagnosis_quality_summary;

SELECT * FROM improvement_opportunities;

SELECT * FROM readmission_analysis;

SELECT * FROM provider_benchmarking;

SELECT * FROM provider_quality_score_model;