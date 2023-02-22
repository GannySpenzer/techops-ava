output "bucket_name" {
  value = local.bucket_name
}

output "bucket_acl_id" {
  value = aws_s3_bucket_acl.this.id
}
