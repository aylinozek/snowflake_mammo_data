-- Warehouse and credit limit
USE ROLE SYSADMIN;

CREATE WAREHOUSE IF NOT EXISTS learn_wh
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE RESOURCE MONITOR learn_monitor
    WITH CREDIT_QUOTA = 30
    FREQUENCY = MONTHLY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS ON 80 PERCENT DO NOTIFY
             ON 100 PERCENT DO SUSPEND;

ALTER WAREHOUSE learn_wh SET RESOURCE_MONITOR = learn_monitor;

-- Database and schemas
USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;

CREATE DATABASE IF NOT EXISTS mammo_db;
CREATE SCHEMA IF NOT EXISTS mammo_db.raw;        -- data exactly as received
CREATE SCHEMA IF NOT EXISTS mammo_db.clean;      -- typed, decoded, checked
CREATE SCHEMA IF NOT EXISTS mammo_db.analytics;  -- views and results for people