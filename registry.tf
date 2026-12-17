variable "enable_application_registry" {
  description = "Opt in to creating private ECR repositories; no resources are applied by CI."
  type        = bool
  default     = false
}

resource "aws_ecr_repository" "application" {
  for_each             = var.enable_application_registry ? toset(["credit-verification-api", "credit-verification-web"]) : toset([])
  name                 = each.key
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

output "application_repository_urls" {
  value = { for name, repository in aws_ecr_repository.application : name => repository.repository_url }
}
