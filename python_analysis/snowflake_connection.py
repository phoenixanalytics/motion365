import os
import snowflake.connector


def get_connection():
    return snowflake.connector.connect(
        enable_server_session_keep_alive_auto_detection=False,
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ["SNOWFLAKE_USER"],
        warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        role=os.environ["SNOWFLAKE_ROLE"],
        database="MOTION365",
        schema="DEV_AMYBIRDEE",
        authenticator="SNOWFLAKE_JWT",
        private_key_file=os.environ["SNOWFLAKE_KEY_PATH"],
        private_key_password=os.environ[
    "DBT_ENV_SECRET_KEY_PASSPHRASE"
]
    )


if __name__ == "__main__":
    with get_connection() as conn:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT COUNT(*) FROM MOTION365.RAW.PRODUCTS"
            )
            print("Product count:", cursor.fetchone()[0])