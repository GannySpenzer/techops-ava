# Flink Application (Kinesis Data Analytics)
resource "aws_kinesisanalyticsv2_application" "flink" {
  name                   = "flink-${var.name}-app-${module.this.stage}"
  runtime_environment    = var.flink_runtime_environment
  service_execution_role = aws_iam_role.flink.arn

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
          "kinesis.stream.name"    = aws_kinesis_stream.main.name
          "dynamodb.table.name"    = aws_dynamodb_table.staging.name
          "opensearch.endpoint"    = aws_opensearch_domain.main.endpoint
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
      Name = "${var.name}-flink"
    }
  )
}
