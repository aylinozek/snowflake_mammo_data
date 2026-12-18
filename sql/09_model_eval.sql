-- Requires analytics.predictions, which is created by
-- notebooks/02_models.ipynb.

USE ROLE SYSADMIN;
USE WAREHOUSE learn_wh;
USE DATABASE mammo_db;

-- Model Evaluation Metrics 

CREATE OR REPLACE VIEW analytics.v_model_confusion AS
SELECT model,
       COUNT_IF(actual = 1 AND predicted = 1) AS tp,
       COUNT_IF(actual = 0 AND predicted = 0) AS tn,
       COUNT_IF(actual = 0 AND predicted = 1) AS fp,
       COUNT_IF(actual = 1 AND predicted = 0) AS fn,
       COUNT(*)                               AS n
FROM analytics.predictions
GROUP BY model;

CREATE OR REPLACE VIEW analytics.v_model_metrics AS
SELECT model, n, tp, tn, fp, fn,
       ROUND((tp + tn) / n, 3) AS accuracy,
       ROUND(tp / NULLIF(tp + fn, 0), 3)  AS sensitivity,
       ROUND(tn / NULLIF(tn + fp, 0), 3)  AS specificity,
       ROUND(tp / NULLIF(tp + fp, 0), 3)  AS precision
FROM analytics.v_model_confusion;

SELECT * FROM analytics.v_model_metrics ORDER BY model;

-- Where do the models go wrong (which shape label got predicted wrong)

SELECT p.model, l.shape_label,
       COUNT(*) AS n,
       COUNT_IF(p.predicted <> p.actual) AS errors,
       ROUND(100.0 * COUNT_IF(p.predicted <> p.actual) / COUNT(*), 1) AS error_pct
FROM analytics.predictions p
JOIN analytics.mammo_labeled l ON p.row_id = l.row_id
GROUP BY p.model, l.shape_label
ORDER BY p.model, error_pct DESC;

