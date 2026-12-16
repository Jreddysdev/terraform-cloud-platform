# AWS Cloud Infrastructure Automation

Personal infrastructure-as-code lab. AWS only; no GCP.

## Target architecture
VPC with public/private subnets across two availability zones, EKS managed nodes, ECR, RDS PostgreSQL, S3, IAM, Secrets Manager and CloudWatch. GitHub Actions validates Terraform; Helm and Argo CD deliver applications.

## Status
Initial Terraform networking foundation. EKS, database and delivery integrations are planned, not deployed.

## Safety
Use terraform init, fmt -check, validate and plan before any apply. AWS resources can incur costs; no resources have been provisioned. Do not commit state or credentials.
