import os
import snowflake.snowpark as snowpark
from snowflake.snowpark import functions as F
from dotenv import load_dotenv

def create_session_object() -> snowpark.Session:
    load_dotenv()
    session = snowpark.Session.builder.config(
        "connection_name", os.environ["SNOWFLAKE_CONNECTION_NAME"]
    ).create()
    print("Connected to Snowflake!")
    return session

#SQL Snowpark Translations 05_analysis.sql q4 q7 and q6

def query_q4(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    filtered = df.filter(F.col("severity_label").is_not_null())
    total_count = filtered.count()
    q4 = filtered.group_by(F.col("severity_label")).agg(F.count(F.lit(1)).alias("n"), 
                                                      F.round(100.0 * F.count(F.lit(1)) / total_count, 1).alias("pct")).sort(F.col("pct"), ascending=False)
    return q4


def query_q6(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    banded = df.with_column(
        "AGE_BAND",
        F.when(F.col("AGE").is_null(), F.lit("unknown"))
        .when(F.col("AGE") < 40, F.lit("1: under 40"))
        .when(F.col("AGE") < 50, F.lit("2: 40-49"))
        .when(F.col("AGE") < 60, F.lit("3: 50-59"))
        .when(F.col("AGE") < 70, F.lit("4: 60-69"))
        .otherwise(F.lit("5: 70+")))
    q6 = banded.group_by(F.col("age_band")).agg(F.count(F.lit(1)).alias("n_cases"), 
                                                      F.sum(F.col("severity")).alias("n_malignant"), 
                                                      F.round(100.0 * F.avg(F.col("severity")), 1).alias("malignant_pct")).sort(F.col("age_band"))
    
    return q6

def query_q7(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    filtered = df.with_column('shape_label', F.coalesce(F.col("shape_label"), F.lit("unknown")))
    q7 = filtered.group_by(F.col("shape_label")).agg(F.count(F.lit(1)).alias("n_cases"), 
                                                      F.sum(F.col("severity")).alias("n_malignant"), 
                                                      F.round(100.0 * F.avg(F.col("severity")), 1).alias("malignant_pct")).sort(F.col("malignant_pct"), ascending=False)
    
    return q7

EXPECTED_Q4 = {"benign": 516, "malignant": 445}
EXPECTED_Q6 = {"1: under 40": (131, 14, 10.7), "2: 40-49": (188, 57, 30.3),
               "3: 50-59": (246, 107, 43.5), "4: 60-69": (234, 136, 58.1),
               "5: 70+": (157, 126, 80.3), "unknown": (5, 5, 100.0)}

EXPECTED_Q7 = {"irregular": (400, 315, 78.8), "lobular": (95, 45, 47.4),
               "unknown": (31, 12, 38.7), "round": (224, 38, 17.0),
               "oval": (211, 35, 16.6)}

def check_against_sql(session):
    got4 = {r["SEVERITY_LABEL"]: r["N"] for r in query_q4(session).collect()}
    assert got4 == EXPECTED_Q4, got4
    got6 = {r["AGE_BAND"]: (r["N_CASES"], r["N_MALIGNANT"], float(r["MALIGNANT_PCT"]))
            for r in query_q6(session).collect()}
    assert got6 == EXPECTED_Q6, got6
    got7 = {r["SHAPE_LABEL"]: (r["N_CASES"], r["N_MALIGNANT"], float(r["MALIGNANT_PCT"]))
            for r in query_q7(session).collect()}
    assert got7 == EXPECTED_Q7, got7
    print("Q4, Q6, and Q7 match the SQL results.")

def main(session: snowpark.Session):
    q4 = query_q4(session)
    q6 = query_q6(session)
    q7 = query_q7(session)

    print("Q4 results:")
    q4.show()
    
    print("Q6 results:")
    q6.show()

    print("Q7 results:")
    q7.show()

    check_against_sql(session)

if __name__ == "__main__":
    session = create_session_object()
    try:
        main(session)
    finally:
        session.close()


