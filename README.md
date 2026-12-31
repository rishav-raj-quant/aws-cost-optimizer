# AWS Cost Optimizer — Lambda and Dashboard Prototype

This repository contains a small AWS cost-review dashboard, a Lambda handler and Terraform files for an API Gateway/Lambda deployment.

## Current components

- `lambda/cost_optimizer.py` — mock recommendations, AWS resource scanning and optional remediation actions.
- `local-dev-server.py` and `frontend/` — local dashboard backed by example data.
- `terraform/` — infrastructure definitions for Lambda and API Gateway.
- `terraform/terraform.tfvars.example` — example Terraform variables.

## Mock mode and AWS mode

The Lambda handler defaults to mock mode when `MOCK_MODE` is not set. In mock mode, the dashboard uses sample resources and simulates actions; no AWS resources are changed.

If deployed with `MOCK_MODE=false`, the handler can use the AWS SDK to inspect resources. The code also contains remediation branches for stopping EC2 or RDS instances, deleting EBS volumes or snapshots, releasing Elastic IP addresses, modifying EBS volume types and deleting load balancers. The default Terraform role is read-only, so those write actions will be denied unless a separate, carefully scoped remediation policy is attached.

The `dry_run` request field defaults to `true`. The Terraform Lambda role has also been changed to read-only by default; it no longer receives the stop/delete/modify permissions needed for remediation. If you later add a separate remediation policy, scope it to tagged test resources and review backups, approvals and recovery procedures first.

## Cost estimates

The code uses a small table of approximate prices for selected resource types. Actual AWS charges depend on region, usage, discounts, storage, data transfer and other billing details. The current response's `savings_realized` value is a UI placeholder, not a verified saving from AWS billing data.

## Local use

Run the local development server to inspect the mock dashboard. For cloud deployment, the API Gateway methods now require AWS_IAM authorization. The static browser dashboard does not sign requests with SigV4, so use the local mock server for the unauthenticated demo or place an authenticated backend/proxy in front of the deployed API. Review the IAM policy and Lambda actions first, use a dedicated test account, and keep mock mode enabled until the access controls and recovery plan are verified.

## Limitations

The project is a prototype. It does not currently provide a complete cost-and-usage reconciliation, multi-account governance workflow or independently verified savings report. No production deployment or actual cost reduction is claimed.
