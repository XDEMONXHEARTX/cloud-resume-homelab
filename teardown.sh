#!/usr/bin/env bash
# Teardown the cloud-resume homelab. Safe: only removes what deploy.sh created.
set -euo pipefail
BUCKET="resume-bucket"; ROLE="resume-lambda-role"; REGION="${AWS_REGION:-us-east-1}"
echo "[*] removing Lambda"; aws lambda delete-function --function-name resume-logger --region "$REGION" 2>/dev/null || true
echo "[*] removing IAM role policy + role"
aws iam delete-role-policy --role-name "$ROLE" --policy-name resume-lambda-perms 2>/dev/null || true
aws iam delete-role --role-name "$ROLE" 2>/dev/null || true
echo "[*] emptying + removing bucket"; aws s3 rb "s3://$BUCKET" --force 2>/dev/null || true
echo "[+] torn down."
