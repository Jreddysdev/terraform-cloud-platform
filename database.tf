variable "enable_rds" {
  type    = bool
  default = false
}

resource "aws_db_subnet_group" "lab" {
  count      = var.enable_rds ? 1 : 0
  name       = "portfolio-postgres"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_security_group" "database" {
  count       = var.enable_rds ? 1 : 0
  name        = "portfolio-postgres"
  description = "PostgreSQL access from EKS cluster security group only"
  vpc_id      = aws_vpc.lab.id
}

resource "aws_vpc_security_group_ingress_rule" "database_from_eks" {
  count                        = var.enable_rds && var.enable_eks ? 1 : 0
  security_group_id            = aws_security_group.database[0].id
  referenced_security_group_id = aws_eks_cluster.lab[0].vpc_config[0].cluster_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

resource "aws_db_instance" "lab" {
  count                       = var.enable_rds ? 1 : 0
  identifier                  = "portfolio-postgres"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = "verification"
  username                    = "verification_admin"
  manage_master_user_password = true
  publicly_accessible         = false
  multi_az                    = false
  db_subnet_group_name        = aws_db_subnet_group.lab[0].name
  vpc_security_group_ids      = [aws_security_group.database[0].id]
  backup_retention_period     = 7
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "portfolio-postgres-final"
}

output "database_endpoint" {
  value = try(aws_db_instance.lab[0].address, null)
}
