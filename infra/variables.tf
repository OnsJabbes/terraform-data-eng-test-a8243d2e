variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "s3-glue-rds"
}

variable "s3_bucket_base_name_input" {
  type    = string
  default = "input-bucket"
}

variable "s3_bucket_base_name_scripts" {
  type    = string
  default = "scripts-bucket"
}

variable "s3_bucket_base_name_temp" {
  type    = string
  default = "temp-bucket"
}

variable "s3_bucket_base_name_output" {
  type    = string
  default = "output-bucket"
}

variable "s3_bucket_base_name_rds_load" {
  type    = string
  default = "rds-load-bucket"
}

variable "s3_bucket_base_name_glue_runtime" {
  type    = string
  default = "glue-runtime-bucket"
}

variable "rds_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "rds_allocated_storage" {
  type    = number
  default = 20
}

variable "rds_db_name" {
  type    = string
  default = "appdb"
}

variable "rds_username" {
  type    = string
  default = "postgresadmin"
}

variable "rds_password" {
  type      = string
  sensitive = true
}
