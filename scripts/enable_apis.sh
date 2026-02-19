#!/bin/bash
# Enable required GCP APIs for the infrastructure platform.
# Usage: ./enable_apis.sh [PROJECT_ID]

set -euo pipefail

PROJECT_ID="${1:-$(gcloud config get-value project)}"

echo "Enabling GCP APIs for project: ${PROJECT_ID}"

APIS=(
    "compute.googleapis.com"
    "container.googleapis.com"
    "sqladmin.googleapis.com"
    "storage.googleapis.com"
    "iam.googleapis.com"
    "cloudresourcemanager.googleapis.com"
    "servicenetworking.googleapis.com"
    "monitoring.googleapis.com"
    "logging.googleapis.com"
    "secretmanager.googleapis.com"
    "cloudbuild.googleapis.com"
    "artifactregistry.googleapis.com"
    "binaryauthorization.googleapis.com"
)

for api in "${APIS[@]}"; do
    echo "  Enabling ${api}..."
    gcloud services enable "${api}" --project="${PROJECT_ID}" --quiet
done

echo "All APIs enabled successfully."
