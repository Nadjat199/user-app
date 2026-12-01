resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-${var.environment}-db-subnets"
  subnet_ids = var.database_subnet_ids

  tags = {
    Name = "${var.project_name}-db-subnets"
  }
}
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-${var.environment}-rds-sg"
  description = "Allow PostgreSQL access from EKS"
  vpc_id      = var.vpc_id

  ingress {
    description = "PostgreSQL from EKS"

    from_port = 5432
    to_port   = 5432
    protocol  = "tcp"

    security_groups = [
      var.eks_security_group_id
    ]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-${var.environment}-db"

  engine         = "postgres"
  engine_version = "16"
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = 50
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username

  manage_master_user_password = true

  port = 5432

  db_subnet_group_name = aws_db_subnet_group.main.name

  vpc_security_group_ids = [
    aws_security_group.rds.id
  ]

  publicly_accessible = false
  multi_az            = var.multi_az

  backup_retention_period = 7

  backup_window      = "03:00-04:00"
  maintenance_window = "sun:04:00-sun:05:00"

  auto_minor_version_upgrade = true

  deletion_protection = true
  skip_final_snapshot = false

  final_snapshot_identifier = "${var.project_name}-${var.environment}-final"

  enabled_cloudwatch_logs_exports = [
    "postgresql",
    "upgrade"
  ]

  tags = {
    Name = "${var.project_name}-postgresql"
  }
}