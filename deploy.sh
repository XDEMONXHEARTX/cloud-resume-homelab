#!/usr/bin/env bash
# Deploy the cloud-resume homelab. Idempotent + safe. Uses YOUR AWS CLI creds
# (configure beforehand: aws configure). Never commits secrets.
set -euo pipefail
BUCKET="resume-bucket"
ROLE="resume-lambda-role"
REGION="${AWS_REGION:-us-east-1}"
echo "[*] region=$REGION"

echo "[*] creating private S3 bucket (blocks public access)"
aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
  ${REGION:+--create-bucket-configuration LocationConstraint=$REGION} 2>/dev/null || echo "    (bucket exists)"
aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo "[*] creating IAM role (least privilege)"
aws iam create-role --role-name "$ROLE" \
  --assume-role-policy-document file://policy/lambda_trust.json 2>/dev/null || echo "    (role exists)"
aws iam put-role-policy --role-name "$ROLE" \
  --policy-name resume-lambda-perms --policy-document file://policy/lambda_role.json

echo "[*] packaging + deploying Lambda"
zip -q /tmp/resume_logger.zip lambda/resume_logger.py
aws lambda create-function --function-name resume-logger \
  --runtime python3.12 --handler resume_logger.handler \
  --role "arn:aws:iam::$(aws sts get-caller-identity --query Account --output text):role/$ROLE" \
  --zip-file fileb:///tmp/resume_logger.zip --region "$REGION" 2>/dev/null \
  || aws lambda update-function-code --function-name resume-logger \
     --zip-file fileb:///tmp/resume_logger.zip --region "$REGION" >/dev/null
aws lambda update-function-configuration --function-name resume-logger \
  --environment "Variables={BUCKET=$BUCKET}" --region "$REGION" >/dev/null

echo "[+] deployed: bucket=$BUCKET role=$ROLE lambda=resume-logger"
