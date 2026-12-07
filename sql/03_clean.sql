USE ROLE SYSADMIN;
USE WAREHOUSE LEARN_WH;
USE DATABASE MAMMO_DB;

CREATE OR REPLACE TABLE clean.shape_lookup (shape_code NUMBER, shape_label VARCHAR);
INSERT INTO clean.shape_lookup VALUES (1,'round'),(2,'oval'),(3,'lobular'),(4,'irregular');

CREATE OR REPLACE TABLE clean.margin_lookup (margin_code NUMBER, margin_label VARCHAR);
INSERT INTO clean.margin_lookup VALUES
 (1,'circumscribed'),(2,'microlobulated'),(3,'obscured'),(4,'ill-defined'),(5,'spiculated');

CREATE OR REPLACE TABLE clean.density_lookup (density_code NUMBER, density_label VARCHAR);
INSERT INTO clean.density_lookup VALUES (1,'high'),(2,'iso'),(3,'low'),(4,'fat-containing');

CREATE OR REPLACE TABLE clean.severity_lookup (severity NUMBER, severity_label VARCHAR);
INSERT INTO clean.severity_lookup VALUES (0,'benign'),(1,'malignant');
MAMMO_DB.CLEAN.DENSITY_LOOKUP

CREATE OR REPLACE TABLE clean.mammo AS
SELECT
    row_id,
    TRY_TO_NUMBER(birads)   AS birads,
    TRY_TO_NUMBER(age)      AS age,
    TRY_TO_NUMBER(shape)    AS shape_code,
    TRY_TO_NUMBER(margin)   AS margin_code,
    TRY_TO_NUMBER(density)  AS density_code,
    TRY_TO_NUMBER(severity) AS severity
FROM raw.mammo_raw;

CREATE OR REPLACE VIEW analytics.mammo_labeled AS
SELECT    m.row_id,
    m.age,
    m.birads,
    m.shape_code,
    s.shape_label,
    m.margin_code,
    mg.margin_label,
    m.density_code,
    d.density_label,
    m.severity,
    sv.severity_label
    
FROM clean.mammo m
LEFT JOIN clean.shape_lookup    s  ON m.shape_code   = s.shape_code
LEFT JOIN clean.margin_lookup   mg ON m.margin_code  = mg.margin_code
LEFT JOIN clean.density_lookup  d  ON m.density_code = d.density_code
LEFT JOIN clean.severity_lookup sv ON m.severity     = sv.severity;