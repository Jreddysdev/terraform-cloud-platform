# AWS Cloud Infrastructure Automation

Personal infrastructure-as-code lab. AWS only; no GCP.

## Target architecture
VPC with public/private subnets across two availability zones, EKS managed nodes, ECR, RDS PostgreSQL, S3, IAM, Secrets Manager and CloudWatch. GitHub Actions validates Terraform; Helm and Argo CD deliver applications.

## Status
Initial Terraform networking foundation. EKS, database and delivery integrations are planned, not deployed.

## Safety
Use terraform init, fmt -check, validate and plan before any apply. AWS resources can incur costs; no resources have been provisioned. Do not commit state or credentials.

## Application integration
The [Credit Verification Platform](https://github.com/Jreddysdev/credit-verification-platform) provides separate API and web container builds. This root exposes VPC and public/private subnet IDs and optional private ECR repositories, with immutable tags and scan on push. Set enable_application_registry=true only when reviewing an authorized deployment plan. CI runs formatting, initialization without remote backend and validation only; no credentials or apply. Private subnets currently lack outbound NAT or VPC endpoints. EKS, IAM roles, RDS, managed Kafka, ingress and secret delivery must be designed before deployment. No live infrastructure is claimed.
