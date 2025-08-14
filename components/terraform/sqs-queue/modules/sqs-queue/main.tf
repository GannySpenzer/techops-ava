locals {
  enabled   = coalesce(var.enabled, module.this.enabled, true)
}

data aws_region current {}

resource "aws_sqs_queue" "this" {
  for_each = local.enabled ? var.queues : {}

  name                              = each.value.name
  name_prefix                       = each.value.name_prefix
  delay_seconds                     = each.value.delay_seconds
  max_message_size                  = each.value.max_message_size
  message_retention_seconds         = each.value.message_retention_seconds
  receive_wait_time_seconds         = each.value.receive_wait_time_seconds
  visibility_timeout_seconds        = each.value.visibility_timeout_seconds
  policy                            = each.value.policy
  redrive_policy                    = each.value.redrive_policy
  redrive_allow_policy              = each.value.redrive_allow_policy
  fifo_queue                        = each.value.fifo_queue
  content_based_deduplication       = each.value.content_based_deduplication
  kms_master_key_id                 = each.value.kms_master_key_id
  kms_data_key_reuse_period_seconds = each.value.kms_data_key_reuse_period_seconds
  deduplication_scope               = each.value.deduplication_scope
  fifo_throughput_limit             = each.value.fifo_throughput_limit
  sqs_managed_sse_enabled           = each.value.sqs_managed_sse_enabled

  tags = merge(
    each.value.tags,
    {
      Name        = each.value.name
      Environment = try(each.value.tags.Environment, "unknown")
      ManagedBy   = "terraform"
    }
  )
}

resource "aws_sqs_queue" "dlq" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_dlq == true
  } : {}

  name                              = "${each.value.name}-dlq"
  delay_seconds                     = try(each.value.dlq_config.delay_seconds, 0)
  max_message_size                  = try(each.value.dlq_config.max_message_size, 262144)
  message_retention_seconds         = try(each.value.dlq_config.message_retention_seconds, 1209600) # 14 days
  receive_wait_time_seconds         = try(each.value.dlq_config.receive_wait_time_seconds, 0)
  visibility_timeout_seconds        = try(each.value.dlq_config.visibility_timeout_seconds, 30)
  fifo_queue                        = each.value.fifo_queue
  content_based_deduplication       = each.value.content_based_deduplication
  kms_master_key_id                 = each.value.kms_master_key_id
  kms_data_key_reuse_period_seconds = each.value.kms_data_key_reuse_period_seconds
  sqs_managed_sse_enabled           = each.value.sqs_managed_sse_enabled

  tags = merge(
    each.value.tags,
    {
      Name        = "${each.value.name}-dlq"
      Environment = try(each.value.tags.Environment, "unknown")
      ManagedBy   = "terraform"
      Type        = "DeadLetterQueue"
    }
  )
}

resource "aws_sqs_queue_policy" "this" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.queue_policy != null
  } : {}

  queue_url = aws_sqs_queue.this[each.key].id
  policy    = each.value.queue_policy
}

resource "aws_sqs_queue_policy" "dlq" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_dlq == true && try(v.dlq_config.queue_policy, null) != null
  } : {}

  queue_url = aws_sqs_queue.dlq[each.key].id
  policy    = each.value.dlq_config.queue_policy
}

resource "aws_sqs_queue_redrive_policy" "this" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_dlq == true
  } : {}

  queue_url = aws_sqs_queue.this[each.key].id
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = try(each.value.dlq_config.max_receive_count, 3)
  })

  depends_on = [aws_sqs_queue.dlq]
}

resource "aws_cloudwatch_metric_alarm" "queue_depth" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_alarms == true
  } : {}

  alarm_name          = "${each.value.name}-queue-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "ApproximateNumberOfVisibleMessages"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Average"
  threshold           = try(each.value.alarm_config.queue_depth_threshold, 100)
  alarm_description   = "This metric monitors ${each.value.name} queue depth"
  alarm_actions       = try(each.value.alarm_config.alarm_actions, [])
  ok_actions          = try(each.value.alarm_config.ok_actions, [])

  dimensions = {
    QueueName = aws_sqs_queue.this[each.key].name
  }

  tags = each.value.tags
}

resource "aws_cloudwatch_metric_alarm" "dlq_depth" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_dlq == true && v.create_alarms == true
  } : {}

  alarm_name          = "${each.value.name}-dlq-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ApproximateNumberOfVisibleMessages"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Average"
  threshold           = try(each.value.alarm_config.dlq_depth_threshold, 1)
  alarm_description   = "This metric monitors ${each.value.name} DLQ depth"
  alarm_actions       = try(each.value.alarm_config.alarm_actions, [])

  dimensions = {
    QueueName = aws_sqs_queue.dlq[each.key].name
  }

  tags = each.value.tags
}

resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  for_each = local.enabled? {
    for k, v in var.queues : k => v
    if v.create_dlq == true
  } : {}

  queue_url = aws_sqs_queue.dlq[each.key].id
  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.this[each.key].arn]
  })

  depends_on = [aws_sqs_queue.dlq, aws_sqs_queue.this]
}
