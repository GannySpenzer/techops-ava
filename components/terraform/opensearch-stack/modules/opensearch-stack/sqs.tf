resource "aws_sqs_queue" "export_jobs" {
  name                       = "opx-eus1-sqs-export-jobs-${module.this.stage}"
  delay_seconds              = 0
  max_message_size           = 262144
  message_retention_seconds  = 1209600
  receive_wait_time_seconds  = 20
  visibility_timeout_seconds = 300

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.export_jobs_dlq.arn
    maxReceiveCount     = 3
  })

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-sqs-export-jobs-${module.this.stage}"
    }
  )
}

resource "aws_sqs_queue" "export_jobs_dlq" {
  name                       = "opx-eus1-sqs-export-jobs-dlq-${module.this.stage}"
  delay_seconds              = 0
  max_message_size           = 262144
  message_retention_seconds  = 1209600
  receive_wait_time_seconds  = 20

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-sqs-export-jobs-dlq-${module.this.stage}"
    }
  )
}
