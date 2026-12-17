variable "enable_github_publisher" {
  type    = bool
  default = false
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.enable_github_publisher ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "publisher" {
  count = var.enable_github_publisher ? 1 : 0
  name  = "portfolio-ecr-publisher"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github[0].arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:Jreddysdev/credit-verification-platform:environment:aws-publish"
        }
      }
    }]
  })
  lifecycle {
    precondition {
      condition     = var.enable_application_registry
      error_message = "Enable application repositories before publishing."
    }
  }
}

resource "aws_iam_role_policy" "publisher" {
  count = var.enable_github_publisher ? 1 : 0
  role  = aws_iam_role.publisher[0].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = "*" },
      {
        Effect   = "Allow"
        Action   = ["ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload", "ecr:UploadLayerPart", "ecr:CompleteLayerUpload", "ecr:PutImage", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"]
        Resource = [for repository in aws_ecr_repository.application : repository.arn]
      }
    ]
  })
}

output "github_publisher_role_arn" {
  value = try(aws_iam_role.publisher[0].arn, null)
}
