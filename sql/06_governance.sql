-- Creating read-only analyst role

USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS analyst;

GRANT USAGE ON WAREHOUSE learn_wh TO ROLE analyst;
GRANT USAGE ON DATABASE mammo_db TO ROLE analyst;
GRANT USAGE ON SCHEMA mammo_db.analytics TO ROLE analyst;
GRANT SELECT ON ALL VIEWS IN SCHEMA mammo_db.analytics TO ROLE analyst;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA mammo_db.analytics TO ROLE analyst;

GRANT ROLE analyst TO ROLE SYSADMIN;
SET me = CURRENT_USER();
GRANT ROLE analyst TO USER IDENTIFIER($me);

-- What the role holds (screenshot this)
SHOW GRANTS TO ROLE analyst;

-- Tests. Secondary roles are turned off, otherwise privileges from the user's other roles are combined with analyst's.
USE ROLE analyst;
USE SECONDARY ROLES NONE;
USE WAREHOUSE learn_wh;
SELECT CURRENT_ROLE() AS role, CURRENT_SECONDARY_ROLES() AS secondary_roles;

-- This should go through:
SELECT * FROM mammo_db.analytics.mammo_labeled LIMIT 5;

-- This should fail
SELECT * FROM mammo_db.clean.mammo LIMIT 5;

-- This should fail
CREATE TABLE mammo_db.analytics.analyst_test (x INT);

-- Cleanup 
USE ROLE SYSADMIN;
DROP TABLE IF EXISTS mammo_db.analytics.analyst_test;