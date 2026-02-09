resource "aws_cloudwatch_log_group" "debezium" {
  name              = var.cloudwatch_log_group_debezium_name
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = var.cloudwatch_log_group_debezium_name
    }
  )
}

resource "aws_cloudwatch_log_group" "search_api" {
  name              = var.cloudwatch_log_group_search_api_name
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = var.cloudwatch_log_group_search_api_name
    }
  )
}

resource "aws_cloudwatch_log_group" "flink" {
  name              = var.cloudwatch_log_group_flink_name
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = var.cloudwatch_log_group_flink_name
    }
  )
}

resource "aws_cloudwatch_log_stream" "flink" {
  name           = "flink-application"
  log_group_name = aws_cloudwatch_log_group.flink.name
}

resource "aws_cloudwatch_metric_alarm" "opensearch_cpu" {
  alarm_name          = var.cloudwatch_alarm_opensearch_cpu_name
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.cloudwatch_alarm_opensearch_cpu_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ES"
  period              = var.cloudwatch_alarm_opensearch_cpu_period
  statistic           = "Average"
  threshold           = var.cloudwatch_alarm_opensearch_cpu_threshold
  alarm_description   = "This metric monitors OpenSearch CPU utilization"

  dimensions = {
    DomainName = aws_opensearch_domain.main.domain_name
    ClientId   = data.aws_caller_identity.current.account_id
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "kinesis_iterator_age" {
  alarm_name          = var.cloudwatch_alarm_kinesis_iterator_age_name
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "GetRecords.IteratorAgeMilliseconds"
  namespace           = "AWS/Kinesis"
  period              = var.cloudwatch_alarm_kinesis_iterator_age_period
  statistic           = "Maximum"
  threshold           = var.cloudwatch_alarm_kinesis_iterator_age_threshold
  alarm_description   = "This metric monitors Kinesis iterator age"

  dimensions = {
    StreamName = aws_kinesis_stream.main.name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "search_api_cpu" {
  alarm_name          = var.cloudwatch_alarm_search_api_cpu_name
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.cloudwatch_alarm_search_api_cpu_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = var.cloudwatch_alarm_search_api_cpu_period
  statistic           = "Average"
  threshold           = var.cloudwatch_alarm_search_api_cpu_threshold
  alarm_description   = "This metric monitors Search API ECS CPU utilization"

  dimensions = {
    ClusterName = aws_ecs_cluster.search_api.name
    ServiceName = aws_ecs_service.search_api.name
  }

  tags = var.tags
}

data "aws_caller_identity" "current" {}


resource "aws_cloudwatch_log_group" "background_job" {
  name              = var.cloudwatch_log_group_background_job_name
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = var.cloudwatch_log_group_background_job_name
    }
  )
}
