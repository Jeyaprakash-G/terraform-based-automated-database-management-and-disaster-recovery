import csv
import io
import json
import logging
import os
from urllib.parse import unquote_plus

import boto3
import pymysql


# --------------------------------------------------
# 1. LOGGING CONFIGURATION
# --------------------------------------------------

logger = logging.getLogger()
logger.setLevel(logging.INFO)


# --------------------------------------------------
# 2. AWS SERVICE CLIENTS
# --------------------------------------------------

s3_client = boto3.client("s3")
secrets_client = boto3.client("secretsmanager")
sns_client = boto3.client("sns")


# --------------------------------------------------
# 3. ENVIRONMENT VARIABLES
# --------------------------------------------------

DB_HOST = os.environ["DB_HOST"]
DB_NAME = os.environ["DB_NAME"]
SECRET_ARN = os.environ["SECRET_ARN"]

DB_PORT = int(os.environ.get("DB_PORT", "3306"))

SNS_SUCCESS_ARN = os.environ["SNS_SUCCESS_ARN"]
SNS_FAILURE_ARN = os.environ["SNS_FAILURE_ARN"]


# --------------------------------------------------
# 4. GET DATABASE CREDENTIALS
# --------------------------------------------------

def get_database_credentials():

    logger.info("Fetching database credentials from Secrets Manager.")

    response = secrets_client.get_secret_value(
        SecretId=SECRET_ARN
    )

    secret = json.loads(response["SecretString"])

    username = secret["username"]
    password = secret["password"]

    logger.info("Database credentials retrieved successfully.")

    return username, password


# --------------------------------------------------
# 5. SNS EMAIL NOTIFICATION
# --------------------------------------------------

def send_email_notification(topic_arn, subject, message):

    response = sns_client.publish(
        TopicArn=topic_arn,
        Subject=subject[:100],
        Message=message
    )

    logger.info(
        "SNS notification published. MessageId: %s",
        response.get("MessageId")
    )


# --------------------------------------------------
# 6. READ CSV FROM S3
# --------------------------------------------------

def read_csv_from_s3(bucket_name, object_key):

    logger.info(
        "Downloading CSV: s3://%s/%s",
        bucket_name,
        object_key
    )

    response = s3_client.get_object(
        Bucket=bucket_name,
        Key=object_key
    )

    csv_content = response["Body"].read().decode("utf-8-sig")

    reader = csv.DictReader(io.StringIO(csv_content))

    required_columns = [
        "employee_id",
        "employee_name",
        "email",
        "department",
        "salary"
    ]

    if not reader.fieldnames:
        raise ValueError("CSV header is missing.")

    missing_columns = [
        column for column in required_columns
        if column not in reader.fieldnames
    ]

    if missing_columns:
        raise ValueError(
            f"Missing CSV columns: {missing_columns}"
        )

    rows = list(reader)

    logger.info(
        "CSV read successfully. Total rows: %s",
        len(rows)
    )

    return rows


# --------------------------------------------------
# 7. INSERT RECORDS INTO RDS MYSQL
# --------------------------------------------------

def insert_into_rds(rows):

    username, password = get_database_credentials()

    logger.info("Connecting to RDS MySQL.")

    connection = pymysql.connect(
        host=DB_HOST,
        user=username,
        password=password,
        database=DB_NAME,
        port=DB_PORT,
        connect_timeout=10,
        read_timeout=20,
        write_timeout=20,
        charset="utf8mb4",
        autocommit=False
    )

    try:

        with connection.cursor() as cursor:

            # Create employees table if not exists

            cursor.execute(
                """
                CREATE TABLE IF NOT EXISTS employees (
                    employee_id INT PRIMARY KEY,
                    employee_name VARCHAR(100),
                    email VARCHAR(150),
                    department VARCHAR(100),
                    salary DECIMAL(10,2)
                )
                """
            )

            logger.info("Employees table is ready.")

            if rows:

                values = [
                    (
                        row["employee_id"],
                        row["employee_name"],
                        row["email"],
                        row["department"],
                        row["salary"]
                    )
                    for row in rows
                ]

                cursor.executemany(
                    """
                    INSERT INTO employees (
                        employee_id,
                        employee_name,
                        email,
                        department,
                        salary
                    )
                    VALUES (%s, %s, %s, %s, %s)
                    """,
                    values
                )

        connection.commit()

        logger.info(
            "SUCCESS: %s records inserted into RDS.",
            len(rows)
        )

        return len(rows)

    except Exception:

        connection.rollback()

        logger.exception("RDS insertion failed. Transaction rolled back.")

        raise

    finally:

        connection.close()

        logger.info("RDS connection closed.")


# --------------------------------------------------
# 8. LAMBDA HANDLER
# --------------------------------------------------

def lambda_handler(event, context):

    logger.info("========== LAMBDA EXECUTION STARTED ==========")

    logger.info(
        "Lambda Request ID: %s",
        context.aws_request_id
    )

    total_records = 0
    processed_files = []

    try:

        records = event.get("Records", [])

        if not records:
            raise ValueError("No S3 event records found.")

        for record in records:

            if record.get("eventSource") != "aws:s3":
                continue

            bucket_name = record["s3"]["bucket"]["name"]

            object_key = unquote_plus(
                record["s3"]["object"]["key"]
            )

            if not object_key.lower().endswith(".csv"):

                logger.info(
                    "Skipping non-CSV file: %s",
                    object_key
                )

                continue

            logger.info(
                "Processing file: s3://%s/%s",
                bucket_name,
                object_key
            )

            # Read CSV from S3

            rows = read_csv_from_s3(
                bucket_name,
                object_key
            )

            # Insert records into RDS

            inserted_count = insert_into_rds(rows)

            total_records += inserted_count

            processed_files.append(object_key)

        if not processed_files:
            raise ValueError("No CSV files were processed.")

        # ------------------------------------------
        # SUCCESS EMAIL
        # ------------------------------------------

        success_message = {
            "Status": "SUCCESS",
            "Project": "Level5-DR",
            "Message": "CSV processing completed successfully.",
            "Database": DB_NAME,
            "Total Records Inserted": total_records,
            "Processed Files": processed_files,
            "Lambda Request ID": context.aws_request_id
        }

        logger.info("All CSV records inserted successfully.")

        send_email_notification(
            topic_arn=SNS_SUCCESS_ARN,
            subject="Level5 DR - SUCCESS",
            message=json.dumps(success_message, indent=4)
        )

        logger.info("SUCCESS EMAIL PUBLISHED.")

        logger.info("========== LAMBDA EXECUTION COMPLETED ==========")

        return {
            "statusCode": 200,
            "body": json.dumps(success_message)
        }

    except Exception as exc:

        logger.exception("LAMBDA EXECUTION FAILED.")

        # ------------------------------------------
        # FAILURE EMAIL
        # ------------------------------------------

        failure_message = {
            "Status": "FAILED",
            "Project": "Level5-DR",
            "Message": "CSV processing failed.",
            "Error": str(exc),
            "Records Committed Before Failure": total_records,
            "Processed Files": processed_files,
            "Lambda Request ID": context.aws_request_id
        }

        try:

            send_email_notification(
                topic_arn=SNS_FAILURE_ARN,
                subject="Level5 DR - FAILURE",
                message=json.dumps(failure_message, indent=4)
            )

            logger.info("FAILURE EMAIL PUBLISHED.")

        except Exception:

            logger.exception(
                "Failure email could not be published."
            )

        logger.info("========== LAMBDA EXECUTION FAILED ==========")

        raise
