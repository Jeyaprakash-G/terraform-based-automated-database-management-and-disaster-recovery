import os
import time
import hashlib
import logging
from pathlib import Path

import boto3
from botocore.exceptions import ClientError
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler


# ==================================================
# CONFIGURATION
# ==================================================

WATCH_FOLDER = r"C:\Users\hp\Level5-DR-Automation\Level5-DR-Input"

S3_BUCKET = "level5-dr-hyderabad-678494329917"

AWS_REGION = "ap-south-2"

S3_FOLDER = "incoming/"

LOG_FOLDER = r"C:\Users\hp\Level5-DR-Automation\logs"

# Optional: Set an AWS CLI profile name if required.
AWS_PROFILE = None

STABILITY_CHECK_INTERVAL = 3
MAX_RETRIES = 5


# ==================================================
# LOGGING CONFIGURATION
# ==================================================

os.makedirs(LOG_FOLDER, exist_ok=True)

logging.basicConfig(
    filename=os.path.join(LOG_FOLDER, "s3-monitor.log"),
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

console = logging.StreamHandler()
console.setLevel(logging.INFO)

logging.getLogger().addHandler(console)


# ==================================================
# AWS S3 CONNECTION
# ==================================================

if AWS_PROFILE:
    session = boto3.Session(
        profile_name=AWS_PROFILE,
        region_name=AWS_REGION
    )
else:
    session = boto3.Session(
        region_name=AWS_REGION
    )

s3 = session.client("s3")


def validate_s3_access():

    try:
        s3.head_bucket(Bucket=S3_BUCKET)

        logging.info(
            "Successfully connected to S3 bucket: %s",
            S3_BUCKET
        )

    except ClientError as error:

        logging.error(
            "S3 bucket validation failed: %s",
            error
        )

        raise


# ==================================================
# FILE STABILITY CHECK
# ==================================================

def wait_until_file_stable(file_path):

    previous_size = -1
    stable_count = 0

    while stable_count < 2:

        try:

            current_size = os.path.getsize(file_path)

            if current_size == previous_size and current_size > 0:

                stable_count += 1

            else:

                stable_count = 0

            previous_size = current_size

            time.sleep(STABILITY_CHECK_INTERVAL)

        except FileNotFoundError:

            return False

    return True


# ==================================================
# FILE HASH CALCULATION
# ==================================================

def calculate_file_hash(file_path):

    sha256 = hashlib.sha256()

    with open(file_path, "rb") as file:

        for chunk in iter(lambda: file.read(1024 * 1024), b""):

            sha256.update(chunk)

    return sha256.hexdigest()


# ==================================================
# S3 UPLOAD
# ==================================================

def upload_to_s3(file_path):

    file_path = Path(file_path)

    if file_path.suffix.lower() != ".csv":

        logging.info("Skipping non-CSV file: %s", file_path.name)

        return

    if not file_path.exists():

        return

    logging.info("Detected CSV file: %s", file_path.name)

    if not wait_until_file_stable(str(file_path)):

        logging.warning("File is not available: %s", file_path.name)

        return

    file_hash = calculate_file_hash(str(file_path))

    s3_key = S3_FOLDER + file_path.name

    # Check whether the same file was already uploaded.

    try:

        response = s3.head_object(
            Bucket=S3_BUCKET,
            Key=s3_key
        )

        existing_hash = response.get("Metadata", {}).get("sha256")

        if existing_hash == file_hash:

            logging.info(
                "Duplicate file skipped: %s",
                file_path.name
            )

            return

    except ClientError as error:

        error_code = error.response.get("Error", {}).get("Code")

        if error_code not in ["404", "NoSuchKey", "NotFound"]:

            raise

    # Upload with retry mechanism.

    for attempt in range(1, MAX_RETRIES + 1):

        try:

            s3.upload_file(
                str(file_path),
                S3_BUCKET,
                s3_key,
                ExtraArgs={
                    "Metadata": {
                        "sha256": file_hash
                    },
                    "ContentType": "text/csv"
                }
            )

            logging.info(
                "SUCCESS: Uploaded %s to s3://%s/%s",
                file_path.name,
                S3_BUCKET,
                s3_key
            )

            return

        except Exception as error:

            logging.error(
                "Upload attempt %s failed: %s",
                attempt,
                error
            )

            if attempt < MAX_RETRIES:

                time.sleep(5)

            else:

                logging.error(
                    "Upload failed permanently: %s",
                    file_path.name
                )


# ==================================================
# WATCHDOG EVENT HANDLER
# ==================================================

class CSVFileHandler(FileSystemEventHandler):

    def on_created(self, event):

        if not event.is_directory:

            upload_to_s3(event.src_path)

    def on_moved(self, event):

        if not event.is_directory:

            upload_to_s3(event.dest_path)


# ==================================================
# MAIN FUNCTION
# ==================================================

def main():

    logging.info("======================================")

    logging.info("Starting Level 5 DR File Monitoring")

    logging.info("Monitoring folder: %s", WATCH_FOLDER)

    logging.info("S3 Bucket: %s", S3_BUCKET)

    logging.info("AWS Region: %s", AWS_REGION)

    logging.info("======================================")

    if not os.path.isdir(WATCH_FOLDER):

        raise FileNotFoundError(
            f"Monitoring folder does not exist: {WATCH_FOLDER}"
        )

    validate_s3_access()

    # Process CSV files already present in the folder.

    for file_path in Path(WATCH_FOLDER).glob("*"):

        if file_path.is_file():

            upload_to_s3(str(file_path))

    # Start Watchdog monitoring.

    event_handler = CSVFileHandler()

    observer = Observer()

    observer.schedule(
        event_handler,
        WATCH_FOLDER,
        recursive=False
    )

    observer.start()

    logging.info("Watchdog monitoring started successfully.")

    try:

        while True:

            time.sleep(1)

    except KeyboardInterrupt:

        logging.info("Monitoring stopped by user.")

        observer.stop()

    observer.join()


# ==================================================
# EXECUTION
# ==================================================

if __name__ == "__main__":

    main()