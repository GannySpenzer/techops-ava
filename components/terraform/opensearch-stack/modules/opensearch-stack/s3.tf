
resource "aws_s3_bucket" "flink_config" {
  bucket = var.s3_flink_config_bucket_name

  tags = merge(
    var.tags,
    {
      Name = var.s3_flink_config_bucket_name
    }
  )
}

resource "aws_s3_bucket_versioning" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  versioning_configuration {
    status = var.s3_versioning_enabled ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.s3_encryption_algorithm
    }
  }
}

resource "aws_s3_bucket_public_access_block" "flink_config" {
  bucket = aws_s3_bucket.flink_config.id

  block_public_acls       = var.s3_block_public_access
  block_public_policy     = var.s3_block_public_access
  ignore_public_acls      = var.s3_block_public_access
  restrict_public_buckets = var.s3_block_public_access
}


resource "aws_s3_bucket" "rds_scripts" {
  bucket = var.s3_rds_scripts_bucket_name

  tags = merge(
    var.tags,
    {
      Name = var.s3_rds_scripts_bucket_name
    }
  )
}

resource "aws_s3_bucket_versioning" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  versioning_configuration {
    status = var.s3_versioning_enabled ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.s3_encryption_algorithm
    }
  }
}

resource "aws_s3_bucket_public_access_block" "rds_scripts" {
  bucket = aws_s3_bucket.rds_scripts.id

  block_public_acls       = var.s3_block_public_access
  block_public_policy     = var.s3_block_public_access
  ignore_public_acls      = var.s3_block_public_access
  restrict_public_buckets = var.s3_block_public_access
}


resource "aws_s3_bucket" "records_export" {
  bucket = var.s3_records_export_bucket_name

  tags = merge(
    var.tags,
    {
      Name = var.s3_records_export_bucket_name
    }
  )
}

resource "aws_s3_bucket_versioning" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  versioning_configuration {
    status = var.s3_versioning_enabled ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.s3_encryption_algorithm
    }
  }
}

resource "aws_s3_bucket_public_access_block" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  block_public_acls       = var.s3_block_public_access
  block_public_policy     = var.s3_block_public_access
  ignore_public_acls      = var.s3_block_public_access
  restrict_public_buckets = var.s3_block_public_access
}

resource "aws_s3_bucket_lifecycle_configuration" "records_export" {
  bucket = aws_s3_bucket.records_export.id

  rule {
    id     = "delete-old-exports"
    status = "Enabled"

    expiration {
      days = var.s3_records_export_lifecycle_days
    }

    noncurrent_version_expiration {
      noncurrent_days = var.s3_records_export_noncurrent_version_days
    }
  }
}
