USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;
USE DATABASE mammo_db;

SELECT (SELECT COUNT(*) FROM raw.mammo_raw)  AS raw_rows,
       (SELECT COUNT(*) FROM clean.mammo)  AS clean_rows;

-- Q1 Missing values per column
-- Null counts in the cleaned data
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(birads) AS birads_missing,
    COUNT(*) - COUNT(age) AS age_missing,
    COUNT(*) - COUNT(shape_code) AS shape_missing,
    COUNT(*) - COUNT(margin_code) AS margin_missing,
    COUNT(*) - COUNT(density_code) AS density_missing,
    COUNT(*) - COUNT(severity) AS severity_missing
FROM clean.mammo;

-- Null counts in the raw data
SELECT
    COUNT_IF(birads = '?') AS birads_q,
    COUNT_IF(age = '?') AS age_q,
    COUNT_IF(shape = '?') AS shape_q,
    COUNT_IF(margin = '?') AS margin_q,
    COUNT_IF(density = '?') AS density_q,
    COUNT_IF(severity = '?') AS severity_q
FROM raw.mammo_raw;

-- if the two queries above turned the same values no need the next one
-- below check if anything that is NOT ? received NULL during cleaning

SELECT r.*
FROM raw.mammo_raw r
JOIN clean.mammo c ON r.row_id = c.row_id
WHERE (r.birads  <> '?' AND c.birads IS NULL)
   OR (r.age <> '?' AND c.age IS NULL)
   OR (r.shape <> '?' AND c.shape_code IS NULL)
   OR (r.margin <> '?' AND c.margin_code IS NULL)
   OR (r.density <> '?' AND c.density_code IS NULL)
   OR (r.severity<> '?' AND c.severity IS NULL);

-- Q2 Complete raw count and percentage

WITH complete AS (
SELECT 
COUNT(*) AS total_rows,
COUNT_IF(age IS NOT NULL AND 
         shape_code IS NOT NULL AND
         margin_code IS NOT NULL AND
         density_code IS NOT NULL) AS complete_rows
FROM clean.mammo
)
SELECT 
ROUND(100.0*complete_rows/total_rows,1) AS pct_complete
FROM complete;

-- Range Checks

SELECT
    MIN(birads) AS birads_min, MAX(birads) AS birads_max,
    MIN(age) AS age_min, MAX(age) AS age_max,
    MIN(shape_code) AS shape_min, MAX(shape_code) AS shape_max,
    MIN(margin_code) AS margin_min, MAX(margin_code) AS margin_max,
    MIN(density_code) AS density_min, MAX(density_code) AS density_max,
    MIN(severity) AS severity_min, MAX(severity) AS severity_max
FROM clean.mammo;

--Q3: Out-of-range values per column
-- Rows outside the specified ranges

SELECT row_id, birads, age, shape_code, margin_code, density_code, severity
FROM clean.mammo
WHERE birads NOT BETWEEN 1 AND 5
   OR age NOT BETWEEN 18 AND 100
   OR shape_code NOT BETWEEN 1 AND 4
   OR margin_code NOT BETWEEN 1 AND 5
   OR density_code NOT BETWEEN 1 AND 4
   OR severity NOT IN (0, 1)
ORDER BY row_id;

SELECT
    COUNT_IF(birads NOT BETWEEN 1 AND 5)   AS birads_bad,
    COUNT_IF(age NOT BETWEEN 18 AND 100) AS age_bad,
    COUNT_IF(shape_code NOT BETWEEN 1 AND 4) AS shape_bad,
    COUNT_IF(margin_code NOT BETWEEN 1 AND 5) AS margin_bad,
    COUNT_IF(density_code NOT BETWEEN 1 AND 4)  AS density_bad,
    COUNT_IF(severity NOT IN (0, 1)) AS severity_bad
FROM clean.mammo;

-- after running the above query: all out-of-range values are coming from BI-RADS, so this only concerns model B

-- Model (A): age, shape, margin, density as predictors, severity as target
-- Dataset preparation: dropping nulls and out-of-range values

CREATE OR REPLACE VIEW clean.mammo_model_a AS
SELECT row_id, age, shape_code, margin_code, density_code, severity
FROM clean.mammo
WHERE age BETWEEN 18 AND 100
  AND shape_code BETWEEN 1 AND 4
  AND margin_code BETWEEN 1 AND 5
  AND density_code BETWEEN 1 AND 4
  AND severity IN (0, 1);

-- Model B : BI-RADS experiments: same rules plus valid BI-RADS
-- Dataset preparation: dropping nulls and out-of-range values

CREATE OR REPLACE VIEW clean.mammo_model_b AS
SELECT row_id, birads, age, shape_code, margin_code, density_code, severity
FROM clean.mammo
WHERE birads BETWEEN 1 AND 5
  AND age BETWEEN 18 AND 100
  AND shape_code BETWEEN 1 AND 4
  AND margin_code BETWEEN 1 AND 5
  AND density_code BETWEEN 1 AND 4
  AND severity IN (0, 1);

-- Numbers for Snowflake cross check
SELECT COUNT(*) AS n, SUM(age) AS age_sum, SUM(severity) AS malignant
FROM clean.mammo_model_a;