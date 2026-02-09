resource "aws_kinesis_stream" "main" {
  name             = var.kinesis_stream_name
  retention_period = var.kinesis_retention_period
  shard_count      = var.kinesis_stream_mode == "PROVISIONED" ? var.kinesis_shard_count : null

  shard_level_metrics = [
    "IncomingBytes",
    "IncomingRecords",
    "OutgoingBytes",
    "OutgoingRecords",
  ]

  stream_mode_details {
    stream_mode = var.kinesis_stream_mode
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-stream"
    }
  )
}
