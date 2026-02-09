resource "aws_sqs_queue" "export_jobs" {
  name                       = var.sqs_export_jobs_name
  delay_seconds              = var.sqs_delay_seconds
  max_message_size           = var.sqs_max_message_size
  message_retention_seconds  = var.sqs_message_retention_seconds
  receive_wait_time_seconds  = var.sqs_receive_wait_time_seconds
  visibility_timeout_seconds = var.sqs_visibility_timeout_seconds

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.export_jobs_dlq.arn
    maxReceiveCount     = var.sqs_max_receive_count
  })

  tags = merge(
    var.tags,
    {
      Name = var.sqs_export_jobs_name
    }
  )
}

resource "aws_sqs_queue" "export_jobs_dlq" {
  name                       = var.sqs_export_jobs_dlq_name
  delay_seconds              = var.sqs_delay_seconds
  max_message_size           = var.sqs_max_message_size
  message_retention_seconds  = var.sqs_message_retention_seconds
  receive_wait_time_seconds  = var.sqs_receive_wait_time_seconds

  tags = merge(
    var.tags,
    {
      Name = var.sqs_export_jobs_dlq_name
    }
  )
}
