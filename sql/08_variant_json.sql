USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;
USE DATABASE mammo_db;

CREATE OR REPLACE TABLE raw.data_dictionary_json (doc VARIANT);

INSERT INTO raw.data_dictionary_json
SELECT PARSE_JSON($$[
  {"feature":"shape","code":1,"label":"round"},
  {"feature":"shape","code":2,"label":"oval"},
  {"feature":"shape","code":3,"label":"lobular"},
  {"feature":"shape","code":4,"label":"irregular"},
  {"feature":"margin","code":1,"label":"circumscribed"},
  {"feature":"margin","code":2,"label":"microlobulated"},
  {"feature":"margin","code":3,"label":"obscured"},
  {"feature":"margin","code":4,"label":"ill-defined"},
  {"feature":"margin","code":5,"label":"spiculated"},
  {"feature":"density","code":1,"label":"high"},
  {"feature":"density","code":2,"label":"iso"},
  {"feature":"density","code":3,"label":"low"},
  {"feature":"density","code":4,"label":"fat-containing"},
  {"feature":"severity","code":0,"label":"benign"},
  {"feature":"severity","code":1,"label":"malignant"}
]$$);MAMMO_DB.RAW.DATA_DICTIONARY_JSON

--Tests
SELECT TYPEOF(doc) AS kind, ARRAY_SIZE(doc) AS n_entries FROM raw.data_dictionary_json;

SELECT doc[0] AS first_entry,
       doc[0]:label::STRING AS first_label
FROM raw.data_dictionary_json;

-- Unpacking the json into a table and save the table version 

CREATE OR REPLACE TABLE clean.dim_dictionary AS
SELECT f.index + 1 AS seq,
       f.value:feature::STRING AS feature,
       f.value:code::NUMBER AS code,
       f.value:label::STRING   AS label
FROM raw.data_dictionary_json, 
    LATERAL FLATTEN(input => doc) f;

-- Check if any dictionary rows with no exact match in the lookup tables (expect 0 rows):
SELECT d.*
FROM clean.dim_dictionary d
LEFT JOIN (
    SELECT 'shape' AS feature, shape_code AS code, shape_label AS label FROM clean.shape_lookup
    UNION ALL SELECT 'margin', margin_code, margin_label FROM clean.margin_lookup
    UNION ALL SELECT 'density', density_code, density_label FROM clean.density_lookup
    UNION ALL SELECT 'severity', severity, severity_label FROM clean.severity_lookup
) l ON d.feature = l.feature AND d.code = l.code AND d.label = l.label
WHERE l.code IS NULL;


