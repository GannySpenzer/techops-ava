# CloudWatch Log Group for Debezium
resource "aws_cloudwatch_log_group" "debezium" {
  name              = "/aws/ecs/opx-eus1-debezium-dev"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "/aws/ecs/opx-eus1-debezium-dev"
    }
  )
}

# CloudWatch Log Group for Search API
resource "aws_cloudwatch_log_group" "search_api" {
  name              = "/aws/ecs/opx-eus1-searchapi-dev"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "/aws/ecs/opx-eus1-searchapi-dev"
    }
  )
}

# CloudWatch Log Group for Flink
resource "aws_cloudwatch_log_group" "flink" {
  name              = "/aws/kinesisanalytics/opx-eus1-flink-dev"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "/aws/kinesisanalytics/opx-eus1-flink-dev"
    }
  )
}

# CloudWatch Log Stream for Flink
resource "aws_cloudwatch_log_stream" "flink" {
  name           = "flink-application"
  log_group_name = aws_cloudwatch_log_group.flink.name
}

# CloudWatch Log Group for API Gateway
resource "aws_cloudwatch_log_group" "api_gateway" {
  name              = "/aws/apigateway/opx-eus1-apigw-dev"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "/aws/apigateway/opx-eus1-apigw-dev"
    }
  )
}

# CloudWatch Metric Alarm for OpenSearch CPU
resource "aws_cloudwatch_metric_alarm" "opensearch_cpu" {
  alarm_name          = "opx-eus1-alarm-opensearch-cpu-dev"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ES"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors OpenSearch CPU utilization"

  dimensions = {
    DomainName = aws_opensearch_domain.main.domain_name
    ClientId   = data.aws_caller_identity.current.account_id
  }

  tags = var.tags
}

# CloudWatch Metric Alarm for Kinesis Iterator Age
resource "aws_cloudwatch_metric_alarm" "kinesis_iterator_age" {
  alarm_name          = "opx-eus1-alarm-kinesis-age-dev"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "GetRecords.IteratorAgeMilliseconds"
  namespace           = "AWS/Kinesis"
  period              = "300"
  statistic           = "Maximum"
  threshold           = "60000"
  alarm_description   = "This metric monitors Kinesis iterator age"

  dimensions = {
    StreamName = aws_kinesis_stream.main.name
  }

  tags = var.tags
}

# CloudWatch Metric Alarm for ECS Service CPU
resource "aws_cloudwatch_metric_alarm" "search_api_cpu" {
  alarm_name          = "opx-eus1-alarm-searchapi-cpu-dev"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors Search API ECS CPU utilization"

  dimensions = {
    ClusterName = aws_ecs_cluster.search_api.name
    ServiceName = aws_ecs_service.search_api.name
  }

  tags = var.tags
}

# Data source for current account
data "aws_caller_identity" "current" {}
