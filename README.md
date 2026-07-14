# Cloud Resume Homelab — AWS Portfolio Project

Infrastructure-as-code that provisions a small but real AWS footprint: a private S3
bucket, a least-privilege IAM role, and a Lambda that logs an event to CloudWatch.
Designed to be deployed with the AWS CLI — proof you can stand up cloud infrastructure,
not just describe it.

This is an ORIGINAL implementation, inspired by (not copied from) the "Cloud Engineering
Roadmap 2026" and beginner AWS project guides (S3 + IAM + Lambda patterns).

## Why this gets you hired
Cloud / support-engineering roles (AWS-heavy, $90k–130k) want someone who can *provision
and secure* infrastructure. This repo shows: IaC thinking, least-privilege IAM, and a
working Lambda — the baseline cloud-engineer signal. Pair it with the AWS SAA cert.

## What it provisions
- `resume-bucket` — private S3 bucket (block public access).
- `resume-lambda-role` — IAM role with ONLY `logs:*` + `s3:GetObject` on that bucket.
- `resume-logger` Lambda — Python, writes a structured event to CloudWatch Logs.

## Deploy
```bash
# configure AWS CLI with your own creds (never committed)
export AWS_REGION=us-east-1
./deploy.sh
```
`deploy.sh` creates the bucket, blocks public access, creates the role + policy,
and deploys the Lambda. `teardown.sh` removes everything.

## Files
- `deploy.sh` / `teardown.sh` — the IaC workflow (idempotent, safe).
- `lambda/resume_logger.py` — the function.
- `policy/lambda_role.json` — least-privilege trust + permissions.
- `README.md`

## Status
Portfolio project demonstrating cloud provisioning + IAM hygiene behind the
Introduction to AWS certification. Next step: AWS Solutions Architect Associate.
