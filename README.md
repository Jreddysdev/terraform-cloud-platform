# AWS Cloud Infrastructure Automation

Personal infrastructure-as-code lab. AWS only; no GCP.

## Target architecture
VPC with public/private subnets across two availability zones, EKS managed nodes, ECR, RDS PostgreSQL, S3, IAM, Secrets Manager and CloudWatch. GitHub Actions validates Terraform; Helm and Argo CD deliver applications.

## Validation evidence

[Terraform CI build #12](https://github.com/Jreddysdev/terraform-cloud-platform/actions/runs/49994950864) passed configuration validation. No authenticated AWS plan, apply or live deployment has been performed.

## Local review

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```
Run from the Terraform root. Review opt-in flags and IAM trust before any authorized cloud plan.

## Status
Networking, opt-in ECR, EKS, RDS and NAT definitions are included. No infrastructure deployed.

## Safety
Use terraform init, fmt -check, validate and plan before any apply. AWS resources can incur costs; no resources have been provisioned. Do not commit state or credentials.

## Application integration
The [Credit Verification Platform](https://github.com/Jreddysdev/credit-verification-platform) provides separate API and web container builds. This root exposes VPC and public/private subnet IDs and optional private ECR repositories, with immutable tags and scan on push. Set enable_application_registry=true only when reviewing an authorized deployment plan. CI runs formatting, initialization without remote backend and validation only; no credentials or apply. Private subnets have optional single-AZ NAT connectivity. Managed Kafka and ingress remain unimplemented; workload identity and secret-delivery configuration are described below. No live infrastructure is claimed.

## Opt-in application infrastructure
All four switches default to false: enable_eks, enable_rds, enable_nat and enable_application_registry. The base VPC and subnets are not gated; do not run apply even with the default flags without approval. EKS requires NAT in this design; API access is private by default, with optional explicitly trusted public IPv4 CIDRs. Nodes use AWS-managed policies, including CNI permissions on the node role as a lab simplification. RDS is single-AZ, encrypted, private, with a managed master secret, seven-day backup retention and deletion protection. A separate least-privilege application database user and secret delivery must be configured before deployment. NAT is single-AZ and not highly available. Actual availability, IAM permissions, provider plans, costs and live connectivity have not been verified. The companion [Helm chart](https://github.com/Jreddysdev/gitops-cicd-platform/tree/main/charts/verification) is a deployment starting point. CI never applies changes.

## Secure delivery and secret access
Two new opt-in flags default to false: enable_github_publisher and enable_workload_secrets. GitHub federation trusts only the credit-verification-platform repository's aws-publish environment and STS audience. The role can push to the two application ECR repositories, not deploy infrastructure. Configure environment approvals and main-only deployment branches before any authorized publish. Reuse an existing account GitHub OIDC provider by importing it if necessary. The secret resource is metadata only; no secret version or plaintext credentials are stored in Terraform. A dedicated EKS Pod Identity association grants the external-secrets/verification-secret-reader controller access to the single application secret, not the RDS master secret. Populate DB_USER, POSTGRES_PASSWORD and JWT_SECRET securely after creating a least-privilege database user. External Secrets installation and runtime validation remain prerequisites. No apply or publication was performed.
