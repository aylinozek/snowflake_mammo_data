USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;
USE DATABASE mammo_db;

CREATE OR REPLACE TABLE clean.mammo_clone CLONE clean.mammo;
SELECT COUNT(*) AS rows_original FROM clean.mammo_clone;   -- 961

-- to try time travel 1. a DELETE is performed on the cloned data
DELETE FROM clean.mammo_clone WHERE shape_code = 4;
SET bad_qid = LAST_QUERY_ID();
SELECT $bad_qid;
SELECT COUNT(*) AS rows_after_delete FROM clean.mammo_clone;
-- returns 561 rows

--now to go back 
SELECT COUNT(*) AS rows_before_delete
FROM clean.mammo_clone BEFORE (STATEMENT => $bad_qid);
--returns 961

--restore the table before the wrong delete
CREATE OR REPLACE TABLE clean.mammo_restored
    CLONE clean.mammo_clone BEFORE (STATEMENT => $bad_qid);

-- Which rows were deleted? (should return 400)
SELECT COUNT(*) AS recovered_rows
FROM clean.mammo_restored r
LEFT JOIN clean.mammo_clone c ON r.row_id = c.row_id
WHERE c.row_id IS NULL;

-- Is the restored table identical to the original? (should return 0)
SELECT COUNT(*) AS differences
FROM (SELECT * FROM clean.mammo EXCEPT SELECT * FROM clean.mammo_restored);

-- 2. a DROP is performed
DROP TABLE clean.mammo_clone;
SELECT COUNT(*) FROM clean.mammo_clone; --check if dropped
UNDROP TABLE clean.mammo_clone;
SELECT COUNT(*) FROM clean.mammo_clone; -- back

-- retention time feature: for example, if some rows were accidentally deleted today, the previous state can be potentially recovered using Time Travel within the retention period.

--standard edition would allow only one day of time travel retention, enterprise gives up to 90
ALTER TABLE clean.mammo SET DATA_RETENTION_TIME_IN_DAYS = 7;
SHOW TABLES LIKE 'MAMMO' IN SCHEMA clean;

--clean-up
DROP TABLE IF EXISTS clean.mammo_clone;
DROP TABLE IF EXISTS clean.mammo_restored;