import os
from dotenv import load_dotenv
from snowflake.snowpark import Session


def get_session() -> Session:
    load_dotenv()
    session = Session.builder.config(
        "connection_name", os.environ["SNOWFLAKE_CONNECTION_NAME"]).create()
    session.use_role("SYSADMIN")
    session.use_warehouse("LEARN_WH")
    session.use_database("MAMMO_DB")
    session.use_schema("CLEAN")
    return session