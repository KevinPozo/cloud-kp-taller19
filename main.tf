provider "aws" {
  region = "us-east-1"
}

# ==========================================
# SECURITY GROUP
# ==========================================
resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = "vpc-0478126e7e1a4196b"

  tags = {
    Name = "SG-RDS"
  }
}

# Permitir conexiones PostgreSQL desde la VPC (172.31.0.0/16)
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id = aws_security_group.mi-sg-rds.id
  cidr_ipv4         = "172.31.0.0/16"
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# ==========================================
# DB SUBNET GROUP
# ==========================================
resource "aws_db_subnet_group" "mi-subnet-group" {
  name = "mi-subnet-group-rds"
  subnet_ids = [
    "subnet-067cc818a55b87b47",
    "subnet-08923e9f24d3f6747",
    "subnet-087f486189810f184"
  ]

  tags = {
    Name = "Mi-Subnet-Group-RDS"
  }
}

# ==========================================
# RDS MULTI-AZ CLUSTER
# ==========================================
resource "aws_rds_cluster" "mi-cluster" {
  cluster_identifier        = "mi-cluster-postgresql"
  engine                    = "postgres"
  engine_version            = "16"
  db_cluster_instance_class = "db.c6gd.medium"

  # Almacenamiento
  allocated_storage = 100
  storage_type      = "io1"
  iops              = 1000

  # Base de datos
  database_name   = "midatabase"
  master_username = "postgres"
  master_password = "Lolo2002"
  port            = 5432

  # Configuracion de red (sin forzar availability_zones incompatibles)
  db_subnet_group_name = aws_db_subnet_group.mi-subnet-group.name
  vpc_security_group_ids = [
    aws_security_group.mi-sg-rds.id
  ]
  publicly_accessible = false

  # Backups y seguridad
  backup_retention_period = 1
  storage_encrypted       = true

  # Facilitar la eliminacion en el taller
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "Mi-Cluster-PostgreSQL"
  }
}

output "rds_cluster_endpoint" {
  value = aws_rds_cluster.mi-cluster.endpoint
}

output "rds_cluster_reader_endpoint" {
  value = aws_rds_cluster.mi-cluster.reader_endpoint
}