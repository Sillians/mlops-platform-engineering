import os
import boto3
from botocore.client import Config
from botocore.exceptions import ClientError
import time
import socket


# self-diagnosing
endpoint = os.getenv("SEAWEED_S3_ENDPOINT")
print("SEAWEED_S3_ENDPOINT =", endpoint, flush=True)

if not endpoint:
    raise RuntimeError("SEAWEED_S3_ENDPOINT is not set")


# Add a wait loop
def wait_for_s3(host, port, timeout=60):
    start = time.time()
    while time.time() - start < timeout:
        try:
            with socket.create_connection((host, port), timeout=2):
                print("S3 endpoint is reachable")
                return
        except OSError:
            print("Waiting for S3...")
            time.sleep(2)
    raise TimeoutError("S3 endpoint not reachable")

endpoint = os.getenv("SEAWEED_S3_ENDPOINT")
host = endpoint.replace("http://", "").split(":")[0]
port = int(endpoint.split(":")[-1])
wait_for_s3(host, port)


raw = os.getenv("SEAWEED_S3_BUCKETS", "")
bucket_names = [b.strip() for b in raw.split(",") if b.strip()]
print(bucket_names)

# Create Buckets only if missing
def bucket_exists(s3, name: str) -> bool:
    try:
        s3.head_bucket(Bucket=name)
        return True
    except ClientError as e:
        if e.response["Error"]["Code"] in ("404", "NoSuchBucket"):
            return False
        raise

if not bucket_names:
    raise RuntimeError("No buckets defined in SEAWEED_S3_BUCKETS")



s3 = boto3.client(
    "s3",
    endpoint_url=os.getenv("SEAWEED_S3_ENDPOINT"),
    aws_access_key_id=os.getenv("AWS_ACCESS_KEY_ID"),
    aws_secret_access_key=os.getenv("AWS_SECRET_ACCESS_KEY"),
    config=Config(
        signature_version='s3v4',
        s3={'addressing_style': 'path'} # Force path style
        ),
    region_name="us-east-1",
)

for bucket in bucket_names:
    if bucket_exists(s3, bucket):
        print(f"Bucket already exists: {bucket}", flush=True)
    else:
        s3.create_bucket(Bucket=bucket)
        print(f"Bucket created: {bucket}", flush=True)

print("Bucket initialization complete", flush=True)