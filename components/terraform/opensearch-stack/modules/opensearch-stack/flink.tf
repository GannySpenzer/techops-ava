resource "null_resource" "upload_placeholder_jar" {
  triggers = {
    bucket_id = aws_s3_bucket.flink_config.id
  }

  provisioner "local-exec" {
    command = <<-EOT
      echo "PK" > flink-app-placeholder.jar
      aws s3 cp flink-app-placeholder.jar s3://${aws_s3_bucket.flink_config.id}/flink-app.jar
      rm flink-app-placeholder.jar
    EOT
  }

  depends_on = [aws_s3_bucket.flink_config]
}

resource "aws_kinesisanalyticsv2_application" "flink" {
  count = var.enable_flink_application ? 1 : 0
  
  name                   = "opx-eus1-flink-app-${module.this.stage}"
  runtime_environment    = var.flink_runtime_environment
  service_execution_role = module.iam_flink["flink"].role_arn

  depends_on = [null_resource.upload_placeholder_jar]

  application_configuration {
    application_code_configuration {
      code_content {
        s3_content_location {
          bucket_arn = aws_s3_bucket.flink_config.arn
          file_key   = "flink-app.jar"
        }
      }
      code_content_type = "ZIPFILE"
    }

    flink_application_configuration {
      checkpoint_configuration {
        configuration_type = "DEFAULT"
      }

      monitoring_configuration {
        configuration_type = "CUSTOM"
        log_level          = "INFO"
        metrics_level      = "APPLICATION"
      }

      parallelism_configuration {
        configuration_type   = "CUSTOM"
        parallelism          = var.flink_parallelism
        parallelism_per_kpu  = var.flink_parallelism_per_kpu
        auto_scaling_enabled = true
      }
    }

    environment_properties {
      property_group {
        property_group_id = "FlinkApplicationProperties"
        property_map = {
          "kinesis.stream.name" = aws_kinesis_stream.main.name
          "dynamodb.table.name" = aws_dynamodb_table.staging.name
          "opensearch.endpoint" = aws_opensearch_domain.main.endpoint
        }
      }
    }
  }

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.flink.arn
  }

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-flink-app"
    }
  )
}
