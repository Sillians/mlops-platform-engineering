#!/bin/bash
set -e

# Configure MinIO Client
mc alias set minioserver http://minio:"${MINIO_INTERNAL_PORT}" "${MINIO_ROOT_USER}" "${MINIO_ROOT_PASSWORD}"

# Function to create bucket if variable is set
create_bucket() {
    local BUCKET_NAME=$1
    if [ -n "$BUCKET_NAME" ]; then
        echo "Creating bucket: $BUCKET_NAME"
        mc mb --ignore-existing minioserver/"$BUCKET_NAME"
    else
        echo "Error: Bucket variable is empty, skipping..."
    fi
}

# Create buckets using variables
create_bucket "${MLFLOW_BUCKET_NAME}"
create_bucket "${FEAST_OFFLINE_BUCKET}"
create_bucket "${FEAST_REGISTRY_BUCKET}"
create_bucket "${SP500COMPANIES}"
create_bucket "${STREAMINGDATA_BUCKET}"

echo "Buckets created successfully."