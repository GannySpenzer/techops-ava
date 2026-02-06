# Kinesis Data Stream
resource "aws_kinesis_stream" "main" {
  name             = "kinesis-${var.name}-stream-${module.this.stage}"
  shard_count      = var.kinesis_shard_count
  retention_period = var.kinesis_retention_period

  shard_level_metrics = [
    "IncomingBytes",
    "IncomingRecords",
    "OutgoingBytes",
    "OutgoingRecords",
  ]

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-stream"
    }
  )
}
