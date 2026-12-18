# Mammographic Mass Analysis on Snowflake

**Status: Ongoing project**

Learning project: A personal learning project exploring Snowflake, SQL and machine learning using the UCI Mammographic Mass dataset. It also revisits the final project of my bachelor's degree.

The project includes data loading, cleaning, transformation, SQL-based analysis, and analytical views in Snowflake, as well as k-Nearest Neighbors (kNN) and Artificial Neural Network (ANN) implementations using Python in Snowflake.

> Solely educational demo using public data. Not a diagnostic tool.

## Dataset and credits
Elter, M. (2007). Mammographic Mass [Dataset]. UCI Machine Learning
Repository. https://doi.org/10.24432/C53K6Z

Licensed under CC BY 4.0: https://creativecommons.org/licenses/by/4.0/
Collected at the Institute of Radiology, University Erlangen-Nuremberg
(2003-2006).

Original data: Prof. Dr. Rüdiger Schulz-Wendtland, Institute of Radiology,
Gynaecological Radiology, University Erlangen-Nuremberg, Germany
(images collected 2003-2006). Donated by Matthias Elter (Fraunhofer IIS),
October 2007.

Elter, M. (2007). Mammographic Mass [Dataset]. UCI Machine Learning
Repository. https://doi.org/10.24432/C53K6Z

Introductory paper: Elter, M., Schulz-Wendtland, R., Wittenberg, T. (2007).
The prediction of breast cancer biopsy outcomes using two CAD approaches
that both emphasize an intelligible decision process.
Medical Physics, 34(11), 4164-4172.

This repository is an independent educational project and is not
endorsed by the dataset creators or UCI.

## Technologies

- **Cloud Data Platform:** Snowflake
- **SQL:** Data loading, cleaning, transformations, joins, analytical views and quality checks
- **Machine Learning:** k-Nearest Neighbors (kNN), Multi-Layer Perceptron (MLP)
- **Environment:** Jupyter Notebooks, Snowflake Python


## Snowflake features used
| Feature | What is done | file |
|---|---|---|
| Virtual warehouse | X-Small, auto-suspend 60 s, auto-resume | sql/01_setup.sql |
| Resource monitor | Credit cap: notify at 80%, suspend at 100% | sql/01_setup.sql |
| Database and schemas | raw / clean / analytics layers | sql/01_setup.sql |
| Stage, file format, COPY INTO | Loaded the CSV as text into the raw layer | sql/02_mammo_raw.sql |
| TRY_TO_NUMBER, lookup tables, views | Typed the data, decoded categories, "?" became NULL | sql/03_clean.sql |
| Data quality checks | Missing values, out-of-range values, model views | sql/04_quality_checks.sql |
| CTEs, window functions, HAVING, UNION ALL | Statistics and malignancy rates | sql/05_analysis.sql |
| Roles and grants | Read-only analyst role; access tested with secondary roles off | sql/06_governance.sql |
| Time Travel | Restoring data using time travel feature, retention time adjustment | sql/07_clone_time_travel.sql |
| VARIANT and FLATTEN | load and unpack the data dictionary | sql/08_variant_json.sql |
|Snowpark DataFrame API, to_pandas | | 01_snowpark_eda.ipynb |
|scikit-learn on Snowflake-sourced data and write_pandas | predictions table | 02_models.ipynb |

## Results
Statistics, 
Plots: see docs/
kNN and neural network results.

## Limitations
- Models use complete cases (n = 831). The 130 excluded rows have a lower
  malignancy rate (32.3% vs 48.5%), so results may not transfer to cases
  with missing descriptors.
- 831 rows give wide uncertainty
- Hyperparameters were tuned on the same data, so the cross-validation scores are slightly optimistic.
- BI-RADS is not used in the main models.

## How to reproduce
(Planned: run the SQL files in order, then the notebooks.)

1. Create a Snowflake trial account (Enterprise).
2. Create a virtual environment and run pip install -r requirements.txt.
3. Create a connections.toml entry and a .env file (see .env.example).
4. Run in this order:

| Step | File | Creates |
|---|---|---|
| 1 | sql/01_setup.sql | warehouse, credit monitor, database, schemas |
| 2 | sql/02_load_raw.sql | stage and raw table. Note: upload the data file to the stage, then run the COPY INTO |
| 3 | sql/03_clean.sql | lookup tables, clean table, labelled view |
| 4 | sql/04_quality_checks.sql | quality checks, model A and B views |
| 5 | sql/05_analysis.sql | analysis queries and views |
| 6 | sql/06_governance.sql | read-only analyst role |
| 7 | sql/07_clone_time_travel.sql | clone and Time Travel demo |
| 8 | sql/08_variant_json.sql | JSON data dictionary |
| 9 | python/01_snowpark_translations.py | checks Snowpark against the SQL |
| 10 | notebooks/01_snowpark_eda.ipynb | statistics and plots |
| 11 | notebooks/02_models.ipynb | models, writes `analytics.predictions` |
| 12 | sql/09_model_eval.sql | model evaluation views |


