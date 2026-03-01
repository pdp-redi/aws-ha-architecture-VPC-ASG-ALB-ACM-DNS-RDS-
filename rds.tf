# DB Subnet Group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "${var.project_name}-db-subnet"
  subnet_ids = aws_subnet.private_db_subnet[*].id

  tags = {
    Name = "${var.project_name}-db-subnet"
  }
}

# RDS Instance
resource "aws_db_instance" "db_instance" {
  identifier = "${var.project_name}-db"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.db_instance_type

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_security_group.id]

  multi_az            = true
  publicly_accessible = false

  #   backup_retention_period = 7     # free tier won't accept this
  #   backup_window           = "03:00-04:00"
  #   maintenance_window      = "Mon:04:00-Mon:05:00"

  skip_final_snapshot       = true #false
  final_snapshot_identifier = "${var.environment}-db-final"

  tags = {
    Name        = "${var.project_name}-db"
    Environment = var.environment
    Tier        = "data"
  }
}

# # Add a read replica for the database
# resource "aws_db_instance" "read_replica" {
#   identifier          = "${var.environment}-db-replica"
#   replicate_source_db = aws_db_instance.db_instance.identifier
#   instance_class      = var.db_instance_type
#   publicly_accessible = false

#   tags = {
#     Name = "${var.project_name}-db-replica"
#   }
# }