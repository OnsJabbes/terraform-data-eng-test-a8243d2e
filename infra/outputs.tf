output "random_suffix" {
  value = random_string.suffix.result
}

output "aws_region" {
  value = data.aws_region.current.name
}

output "default_vpc_id" {
  value = data.aws_vpc.default.id
}

output "default_subnet_ids" {
  value = data.aws_subnets.default.ids
}

output "input_bucket_name" {
  value = aws_s3_bucket.input.id
}

output "scripts_bucket_name" {
  value = aws_s3_bucket.scripts.id
}

output "temp_bucket_name" {
  value = aws_s3_bucket.temp.id
}

output "output_bucket_name" {
  value = aws_s3_bucket.output.id
}

output "rds_load_bucket_name" {
  value = aws_s3_bucket.rds_load.id
}

output "glue_runtime_bucket_name" {
  value = aws_s3_bucket.glue_runtime.id
}

output "glue_job_1_script_s3_uri" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_1_script.key}"
}

output "glue_job_2_script_s3_uri" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_2_script.key}"
}

output "glue_job_3_script_s3_uri" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job_3_script.key}"
}

output "glue_job_1_arn" {
  value = aws_glue_job.job1.arn
}

output "glue_job_2_arn" {
  value = aws_glue_job.job2.arn
}

output "glue_job_3_arn" {
  value = aws_glue_job.job3.arn
}

output "rds_instance_address" {
  value = aws_db_instance.main.address
}

output "rds_instance_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "rds_instance_port" {
  value = aws_db_instance.main.port
}

output "rds_instance_arn" {
  value = aws_db_instance.main.arn
}

output "rds_instance_id" {
  value = aws_db_instance.main.id
}

output "rds_instance_username" {
  value = aws_db_instance.main.username
}

output "rds_db_name" {
  value = aws_db_instance.main.db_name
}

output "rds_password" {
  value     = var.rds_password
  sensitive = true
}
