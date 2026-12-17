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