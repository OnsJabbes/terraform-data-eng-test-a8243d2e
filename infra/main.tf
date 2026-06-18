
# ─────────────────────────────────────────────────────────────────────────────
# Remote backend — state stored in S3, locking via DynamoDB
# (Provisioned by the bootstrap/ folder)
# ─────────────────────────────────────────────────────────────────────────────
terraform {
  backend "s3" {
    bucket         = "tfstate-data-eng-test-djkcq5su"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tflock-data-eng-test-djkcq5su"
    encrypt        = true
  }
}

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_region" "current" {}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

locals {
  random_suffix = random_string.suffix.result
  common_tags = {
    ManagedBy = "Terraform"
    Project   = var.project_name
  }
}

resource "random_string" "suffix" {
  length  = 18
  lower   = true
  upper   = false
  numeric = true
  special = false
}

resource "aws_security_group" "glue_rds" {
  name        = "glue-rds-${local.random_suffix}"
  description = "Open access for Glue and RDS testing"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 0
    to_port   = 65535
    protocol  = "tcp"
    self      = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

resource "aws_s3_bucket" "input" {
  bucket = "${var.s3_bucket_base_name_input}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket" "scripts" {
  bucket = "${var.s3_bucket_base_name_scripts}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket" "temp" {
  bucket = "${var.s3_bucket_base_name_temp}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket" "output" {
  bucket = "${var.s3_bucket_base_name_output}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket" "rds_load" {
  bucket = "${var.s3_bucket_base_name_rds_load}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket" "glue_runtime" {
  bucket = "${var.s3_bucket_base_name_glue_runtime}-${local.random_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_object" "glue_job_1_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/glue_job_1.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 1 script")
EOF
}

resource "aws_s3_object" "glue_job_2_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/glue_job_2.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 2 script")
EOF
}

resource "aws_s3_object" "glue_job_3_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/glue_job_3.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 3 script")
EOF
}

resource "aws_iam_role" "glue" {
  name = "glue-role-${local.random_suffix}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy_attachment" "glue_admin" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role" "rds" {
  name = "rds-role-${local.random_suffix}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rds_admin" {
  role       = aws_iam_role.rds.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_db_subnet_group" "main" {
  name       = "rds-subnet-group-${local.random_suffix}"
  subnet_ids = data.aws_subnets.default.ids
  tags       = local.common_tags
}

resource "aws_db_parameter_group" "rds_pg" {
  name   = "rds-pg-${local.random_suffix}"
  family = "postgres15"

  parameter {
    name         = "rds.force_ssl"
    value        = "0"
    apply_method = "immediate"
  }

  tags = local.common_tags
}

resource "aws_db_instance" "main" {
  identifier                          = "postgres-${local.random_suffix}"
  engine                              = "postgres"
  engine_version                      = "15.7"
  instance_class                      = var.rds_instance_class
  allocated_storage                   = var.rds_allocated_storage
  db_name                             = var.rds_db_name
  username                            = var.rds_username
  password                            = var.rds_password
  port                                = 5432
  parameter_group_name                = aws_db_parameter_group.rds_pg.name
  db_subnet_group_name                = aws_db_subnet_group.main.name
  vpc_security_group_ids              = [aws_security_group.glue_rds.id]
  publicly_accessible                 = true
  skip_final_snapshot                 = true
  apply_immediately                   = true
  backup_retention_period             = 0
  deletion_protection                 = false
  auto_minor_version_upgrade          = true
  storage_encrypted                   = false
  multi_az                            = false
  iam_database_authentication_enabled = false

  tags = local.common_tags
}

resource "aws_glue_job" "job1" {
  name         = "glue-job-1-${local.random_suffix}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_1_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [aws_s3_object.glue_job_1_script]
}

resource "aws_glue_job" "job2" {
  name         = "glue-job-2-${local.random_suffix}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_2_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [aws_s3_object.glue_job_2_script]
}

resource "aws_glue_job" "job3" {
  name         = "glue-job-3-${local.random_suffix}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_3_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
    "--db_host"                          = aws_db_instance.main.address
    "--db_port"                          = tostring(aws_db_instance.main.port)
    "--db_name"                          = aws_db_instance.main.db_name
    "--db_user"                          = aws_db_instance.main.username
    "--db_password"                      = var.rds_password
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [aws_s3_object.glue_job_3_script, aws_db_instance.main]
}
