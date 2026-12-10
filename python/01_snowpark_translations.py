import snowflake.snowpark as snowpark
from snowflake.snowpark.functions import avg, coalesce, col, count, lit, when, sum, round
from snowflake.snowpark.session import Session

def create_session_object():

    session = snowpark.Session.builder.config(
        "connection_name", "agaozuc-er55065"
    ).create()

    print("Connected to Snowflake!")
    print(session)

    return session

#SQL Snowpark Translations 05_analysis.sql q4 q7 and q6

def query_q4(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    filtered = df.filter(col("severity_label").is_not_null())
    total_count = filtered.count()
    q4 = filtered.group_by(col("severity_label")).agg(count(lit(1)).alias("n"), 
                                                      round(100.0 * count(lit(1)) / total_count, 1).alias("pct"))
    return q4


def query_q6(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    banded = df.with_column(
        "AGE_BAND",
        when(col("AGE").is_null(), lit("unknown"))
        .when(col("AGE") < 40, lit("1: under 40"))
        .when(col("AGE") < 50, lit("2: 40-49"))
        .when(col("AGE") < 60, lit("3: 50-59"))
        .when(col("AGE") < 70, lit("4: 60-69"))
        .otherwise(lit("5: 70+")))
    q6 = banded.group_by(col("age_band")).agg(count(lit(1)).alias("n_cases"), 
                                                      sum(col("severity")).alias("n_malignant"), 
                                                      round(100.0 * avg(col("severity")), 1).alias("malignant_pct")).sort(col("age_band"))
    
    return q6

def query_q7(session: snowpark.Session):
    df = session.table("MAMMO_DB.ANALYTICS.MAMMO_LABELED")
    filtered = df.with_column('shape_label', coalesce(col("shape_label"), lit("unknown")))
    q7 = filtered.group_by(col("shape_label")).agg(count(lit(1)).alias("n_cases"), 
                                                      sum(col("severity")).alias("n_malignant"), 
                                                      round(100.0 * avg(col("severity")), 1).alias("malignant_pct")).sort(col("shape_label")).sort(col("malignant_pct"), ascending=False)
    
    return q7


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

if __name__ == "__main__":
    session = create_session_object()
    try:
        main(session)
    finally:
        session.close()


