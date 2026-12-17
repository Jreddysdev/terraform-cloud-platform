variable "enable_eks" {
  type    = bool
  default = false
}

variable "eks_admin_cidrs" {
  description = "Explicit trusted public IPv4 CIDRs for optional public API access."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for cidr in var.eks_admin_cidrs : can(cidrnetmask(cidr)) && try(tonumber(split("/", cidr)[1]) >= 24, false)])
    error_message = "Use trusted IPv4 CIDRs of /24 or narrower."
  }
}

resource "aws_iam_role" "cluster" {
  count = var.enable_eks ? 1 : 0
  name  = "portfolio-eks-cluster"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "eks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "cluster" {
  count      = var.enable_eks ? 1 : 0
  role       = aws_iam_role.cluster[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role" "nodes" {
  count = var.enable_eks ? 1 : 0
  name  = "portfolio-eks-nodes"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "nodes" {
  for_each = var.enable_eks ? toset([
    "AmazonEKSWorkerNodePolicy",
    "AmazonEC2ContainerRegistryPullOnly",
    "AmazonEKS_CNI_Policy"
  ]) : toset([])
  role       = aws_iam_role.nodes[0].name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}

resource "aws_eks_cluster" "lab" {
  count    = var.enable_eks ? 1 : 0
  name     = "portfolio-eks"
  role_arn = aws_iam_role.cluster[0].arn

  vpc_config {
    subnet_ids              = aws_subnet.private[*].id
    endpoint_private_access = true
    endpoint_public_access  = length(var.eks_admin_cidrs) > 0
    public_access_cidrs     = length(var.eks_admin_cidrs) > 0 ? var.eks_admin_cidrs : null
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  depends_on                = [aws_iam_role_policy_attachment.cluster]

  lifecycle {
    precondition {
      condition     = var.enable_nat
      error_message = "This lab requires opt-in NAT connectivity before EKS nodes can be provisioned."
    }
  }
}

resource "aws_eks_node_group" "lab" {
  count           = var.enable_eks ? 1 : 0
  cluster_name    = aws_eks_cluster.lab[0].name
  node_group_name = "portfolio-workers"
  node_role_arn   = aws_iam_role.nodes[0].arn
  subnet_ids      = aws_subnet.private[*].id
  instance_types  = ["t3.medium"]
  ami_type        = "AL2023_x86_64_STANDARD"

  scaling_config {
    desired_size = 2
    min_size     = 1
    max_size     = 3
  }

  depends_on = [aws_iam_role_policy_attachment.nodes, aws_route.private_outbound, aws_route_table_association.private]
}

output "eks_cluster_name" {
  value = try(aws_eks_cluster.lab[0].name, null)
}
