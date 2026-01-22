# S3 Bucket for Flink Configuration
resource "aws_s3_bucket" "flink_config" {
  bucket = "opx-eus1-s3-flinkconfig-dev"

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-s3-flinkconfig-dev"
    }
  )
}

resource "aws_s3_bucket_versioning" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket for RDS Credential Scripts
resource "aws_s3_bucket" "rds_scripts" {
  bucket = "opx-eus1-s3-rdsscripts-dev"

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-s3-rdsscripts-dev"
    }
  )
}

resource "aws_s3_bucket_versioning" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket for Records Export
resource "aws_s3_bucket" "records_export" {
  bucket = "opx-eus1-s3-recordsexport-dev"

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-s3-recordsexport-dev"
    }
  )
}

resource "aws_s3_bucket_versioning" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  rule {
    id     = "delete-old-exports"
    status = "Enabled"

    expiration {
      days = 30
    }

    noncurrent_version_expiration {
      noncurrent_days = 7
    }
  }
}
