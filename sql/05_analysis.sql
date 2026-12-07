USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;
USE DATABASE mammo_db;

--Q4: How many cases are there in the data per severity
SELECT severity_label,
       COUNT(*) AS n,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM analytics.mammo_labeled), 1) AS pct
FROM analytics.mammo_labeled
GROUP BY severity_label
ORDER BY severity_label;

-- Q5a Age summary stats (all)
SELECT COUNT(age) AS n_with_age,
       MIN(age) AS min_age,
       MAX(age)  AS max_age,
       ROUND(AVG(age), 1) AS mean_age,
       MEDIAN(age) AS median_age,
       ROUND(STDDEV(age), 1) AS sd_age
FROM analytics.mammo_labeled;

-- Q5b Age summary stats (per severity)
SELECT severity_label,
       COUNT(age) AS n_with_age,
       MIN(age) AS min_age,
       MAX(age) AS max_age,
       ROUND(AVG(age), 1) AS mean_age,
       MEDIAN(age) AS median_age,
       ROUND(STDDEV(age), 1) AS sd_age
FROM analytics.mammo_labeled
GROUP BY severity_label
ORDER BY severity_label;

-- age quartiles
SELECT PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY age) AS q1,
       PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY age) AS median,
       PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY age) AS q3
FROM analytics.mammo_labeled;


-- Q6 Malignancy rate per age band
WITH banded AS (
    SELECT severity,
           CASE WHEN age IS NULL THEN 'unknown'
                WHEN age < 40 THEN '1: under 40'
                WHEN age < 50 THEN '2: 40-49'
                WHEN age < 60 THEN '3: 50-59'
                WHEN age < 70 THEN '4: 60-69'
                ELSE '5: 70+' END AS age_band
    FROM analytics.mammo_labeled
)
SELECT age_band,
       COUNT(*) AS n_cases,
       SUM(severity) AS n_malignant,
       ROUND(100.0 * AVG(severity), 1) AS malignant_pct
FROM banded
GROUP BY age_band
ORDER BY age_band;

-- Q7 Malignancy rate per shape
SELECT COALESCE(shape_label, 'unknown') AS shape,
       COUNT(*) AS n_cases,
       SUM(severity) AS n_malignant,
       ROUND(100.0 * AVG(severity), 1) AS malignant_pct
FROM analytics.mammo_labeled
GROUP BY COALESCE(shape_label, 'unknown')
ORDER BY malignant_pct DESC;


-- Q7b severity by shape in comparison to overall severity cases
WITH overall AS (
    SELECT AVG(severity) AS overall_rate FROM analytics.mammo_labeled
),
per_shape AS (
    SELECT COALESCE(shape_label, 'unknown') AS shape,
           COUNT(*) AS n_cases,
           AVG(severity) AS rate
    FROM analytics.mammo_labeled
    GROUP BY 1
)
SELECT p.shape,
       p.n_cases,
       ROUND(100 * p.rate, 1) AS malignant_pct,
       ROUND(100 * (p.rate - o.overall_rate), 1) AS diff_vs_overall_pts
FROM per_shape p
CROSS JOIN overall o
ORDER BY malignant_pct DESC;

--Q8: Which feature values have a malignancy rate above 60% with at least 20 (if it is rare the percentage might be misleading) cases?

SELECT 'shape' AS feature, shape_label AS value,
    COUNT(*) AS n_cases, 
    ROUND(100 * AVG(severity), 1) AS malignant_pct
    
FROM analytics.mammo_labeled
WHERE shape_label IS NOT NULL
GROUP BY shape_label
HAVING COUNT(*)>=20 AND AVG(severity)>0.6

UNION ALL

SELECT 'density', density_label,
    COUNT(*) AS n_cases, 
    ROUND(100 * AVG(severity), 1) AS malignant_pct
    
FROM analytics.mammo_labeled
WHERE density_label IS NOT NULL
GROUP BY density_label
HAVING COUNT(*)>=20 AND AVG(severity)>0.6

UNION ALL

SELECT 'margin', margin_label,
    COUNT(*) AS n_cases, 
    ROUND(100 * AVG(severity), 1) AS malignant_pct
    
FROM analytics.mammo_labeled
WHERE margin_label IS NOT NULL
GROUP BY margin_label
HAVING COUNT(*)>=20 AND AVG(severity)>0.6

ORDER BY malignant_pct DESC;

-- Q9: Rank margin types by malignancy rate

WITH per_margin AS (
    SELECT margin_label,
           COUNT(*) AS n_cases,
           AVG(severity) AS rate
    FROM analytics.mammo_labeled
    WHERE margin_label IS NOT NULL
    GROUP BY margin_label
)
SELECT RANK() OVER (ORDER BY rate DESC) AS rnk,
       margin_label,
       n_cases,
       ROUND(100 * rate, 1) AS malignant_pct
FROM per_margin
ORDER BY rnk;

--alternative shorter 
SELECT margin_label,
    ROUND(100 * AVG(severity), 1) AS malignancy_pct
FROM analytics.mammo_labeled
WHERE margin_label IS NOT NULL
GROUP BY margin_label
ORDER BY malignancy_pct DESC


--Q10: Within each shape, what percent falls into each margin type?

SELECT shape_label,
       margin_label,
       COUNT(*) AS n,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY shape_label), 1) AS pct_within_shape
FROM analytics.mammo_labeled
WHERE shape_label IS NOT NULL AND margin_label IS NOT NULL
GROUP BY shape_label, margin_label
ORDER BY shape_label, pct_within_shape DESC;

-- below just checking the above query, they have to sum up to 100 all
WITH q10 AS (
    SELECT shape_label, margin_label,
           100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY shape_label) AS pct
    FROM analytics.mammo_labeled
    WHERE shape_label IS NOT NULL AND margin_label IS NOT NULL
    GROUP BY shape_label, margin_label
)
SELECT shape_label, ROUND(SUM(pct), 1) AS total_pct
FROM q10 GROUP BY shape_label;

-- Bias check
SELECT CASE WHEN a.row_id IS NOT NULL THEN 'kept (model A)' ELSE 'dropped' END AS grp,
       COUNT(*) AS n,
       SUM(m.severity) AS n_malignant,
       ROUND(100.0 * AVG(m.severity), 1) AS malignant_pct
FROM clean.mammo m
LEFT JOIN clean.mammo_model_a a ON m.row_id = a.row_id
GROUP BY grp;

-- SAVED VIEWS

-- Severity Summary
CREATE OR REPLACE VIEW analytics.v_severity_summary AS
SELECT severity_label,
       COUNT(*) AS n,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM analytics.mammo_labeled), 1) AS pct
FROM analytics.mammo_labeled
GROUP BY severity_label;


-- Malignancy by age bands
CREATE OR REPLACE VIEW analytics.v_malignancy_by_age_band AS
WITH banded AS (
    SELECT severity,
           CASE WHEN age IS NULL THEN 'unknown'
                WHEN age < 40 THEN '1: under 40'
                WHEN age < 50 THEN '2: 40-49'
                WHEN age < 60 THEN '3: 50-59'
                WHEN age < 70 THEN '4: 60-69'
                ELSE '5: 70+' END AS age_band
    FROM analytics.mammo_labeled
)
SELECT age_band,
       COUNT(*) AS n_cases,
       SUM(severity) AS n_malignant,
       ROUND(100.0 * AVG(severity), 1) AS malignant_pct
FROM banded
GROUP BY age_band;

-- Malignancy by Shape
CREATE OR REPLACE VIEW analytics.v_malignancy_by_shape AS
SELECT COALESCE(shape_label, 'unknown') AS shape,
       COUNT(*) AS n_cases,
       SUM(severity) AS n_malignant,
       ROUND(100.0 * AVG(severity), 1) AS malignant_pct
FROM analytics.mammo_labeled
GROUP BY COALESCE(shape_label, 'unknown');

-- Margin Ranking 
CREATE OR REPLACE VIEW analytics.v_margin_ranking AS
WITH per_margin AS (
    SELECT margin_label,
           COUNT(*) AS n_cases,
           AVG(severity) AS rate
    FROM analytics.mammo_labeled
    WHERE margin_label IS NOT NULL
    GROUP BY margin_label
)
SELECT RANK() OVER (ORDER BY rate DESC) AS rnk,
       margin_label,
       n_cases,
       ROUND(100 * rate, 1) AS malignant_pct
FROM per_margin;