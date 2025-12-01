#!/bin/bash
set -e

# TyCode Website Deployment Script
# Uploads to S3 and invalidates CloudFront cache
# 
# Prerequisites:
#   - AWS CLI installed and configured (aws configure)
#   - Credentials via environment, ~/.aws/credentials, or IAM role
#
# Usage: ./deploy.sh

S3_BUCKET="tycode-static"
CLOUDFRONT_DISTRIBUTION_ID="E3JJ1OF4I8TP6U"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Deploying TyCode website..."

# Upload files to S3 (whitelist: html, css, js, png)
echo "Uploading to s3://${S3_BUCKET}/"
aws s3 sync "$SCRIPT_DIR" "s3://${S3_BUCKET}/" \
    --exclude "*" \
    --include "*.html" \
    --include "*.css" \
    --include "*.js" \
    --include "*.png" \
    --delete

# Create CloudFront invalidation
echo "Creating CloudFront invalidation..."
INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)

echo "Invalidation created: ${INVALIDATION_ID}"
echo "Deployment complete."
