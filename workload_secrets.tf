variable "enable_workload_secrets" {
  type    = bool
  default = false
}

resource "aws_secretsmanager_secret" "runtime" {
  count                   = var.enable_workload_secrets ? 1 : 0
  name                    = "portfolio/verification/runtime"
  recovery_window_in_days = 7
}

resource "aws_eks_addon" "pod_identity" {
  count        = var.enable_workload_secrets && var.enable_eks ? 1 : 0
  cluster_name = aws_eks_cluster.lab[0].name
  addon_name   = "eks-pod-identity-agent"
}

resource "aws_iam_role" "secret_reader" {
  count = var.enable_workload_secrets && var.enable_eks ? 1 : 0
  name  = "portfolio-verification-secret-reader"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })
}

resource "aws_iam_role_policy" "secret_reader" {
  count = var.enable_workload_secrets && var.enable_eks ? 1 : 0
  role  = aws_iam_role.secret_reader[0].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      Resource = aws_secretsmanager_secret.runtime[0].arn
    }]
  })
}

resource "aws_eks_pod_identity_association" "secret_reader" {
  count           = var.enable_workload_secrets && var.enable_eks ? 1 : 0
  cluster_name    = aws_eks_cluster.lab[0].name
  namespace       = "external-secrets"
  service_account = "verification-secret-reader"
  role_arn        = aws_iam_role.secret_reader[0].arn
  depends_on      = [aws_eks_addon.pod_identity]
}
