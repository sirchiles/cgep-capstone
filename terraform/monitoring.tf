# GAP-03 | SOC 2 CC6.7: Detect removal of TLS enforcement.

resource "aws_cloudwatch_event_rule" "uploads_policy_deleted" {
  name        = "${local.name_prefix}-uploads-policy-deleted"
  description = "Detect successful deletion of the uploads bucket policy."

  event_pattern = jsonencode({
    source        = ["aws.s3"]
    "detail-type" = ["AWS API Call via CloudTrail"]
    detail = {
      eventSource = ["s3.amazonaws.com"]
      eventName   = ["DeleteBucketPolicy"]
      requestParameters = {
        bucketName = [aws_s3_bucket.uploads.id]
      }
      errorCode = [{ exists = false }]
    }
  })
}

resource "aws_sns_topic" "compliance_alerts" {
  name = "${local.name_prefix}-compliance-alerts"
}

resource "aws_sns_topic_policy" "compliance_alerts" {
  arn = aws_sns_topic.compliance_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowEventBridgePublish"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.compliance_alerts.arn
    }]
  })
}

resource "aws_cloudwatch_event_target" "compliance_alerts" {
  rule      = aws_cloudwatch_event_rule.uploads_policy_deleted.name
  target_id = "ComplianceAlerts"
  arn       = aws_sns_topic.compliance_alerts.arn

  depends_on = [aws_sns_topic_policy.compliance_alerts]
}