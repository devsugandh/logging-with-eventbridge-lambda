# EventBridge bus
resource "aws_cloudwatch_event_bus" "logging_bus" {
  name = "logging-event-bus"

  tags = var.tags
}

# Rule for ECS events
resource "aws_cloudwatch_event_rule" "ecs_events" {
  name        = "${var.environment}-ecs-events"
  description = "Capture ECS events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.ecs"]
    detail-type = [
      "ECS Task State Change",
      "ECS Service Action",
      "ECS Deployment State Change"
    ]
  })

  tags = var.tags
}

# Rule for RDS events
resource "aws_cloudwatch_event_rule" "rds_events" {
  name        = "${var.environment}-rds-events"
  description = "Capture RDS events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.rds"]
    detail-type = [
      "RDS DB Instance Event",
      "RDS DB Cluster Event",
      "RDS DB Snapshot Event"
    ]
  })

  tags = var.tags
}

# Rule for SES events
resource "aws_cloudwatch_event_rule" "ses_events" {
  name        = "${var.environment}-ses-events"
  description = "Capture SES events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.ses"]
    detail-type = [
      "Bounce",
      "Complaint",
      "Delivery",
      "Send"
    ]
  })

  tags = var.tags
}

# Rule for ElastiCache events
resource "aws_cloudwatch_event_rule" "elasticache_events" {
  name        = "${var.environment}-elasticache-events"
  description = "Capture ElastiCache events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.elasticache"]
    detail-type = [
      "ElastiCache Replication Group Event",
      "ElastiCache Cache Cluster Event"
    ]
  })

  tags = var.tags
}

# Rule for AWS Config events
resource "aws_cloudwatch_event_rule" "config_events" {
  name        = "${var.environment}-config-events"
  description = "Capture AWS Config events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.config"]
    detail-type = [
      "AWS Config Rule Compliance Change",
      "AWS Config Configuration Item Change"
    ]
  })

  tags = var.tags
}

# Rule for CloudTrail events
resource "aws_cloudwatch_event_rule" "cloudtrail_events" {
  name        = "${var.environment}-cloudtrail-events"
  description = "Capture CloudTrail events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.cloudtrail"]
    detail-type = ["AWS API Call via CloudTrail"]
  })

  tags = var.tags
}

# Rule for CloudWatch Logs events
resource "aws_cloudwatch_event_rule" "cloudwatch_logs" {
  name        = "${var.environment}-cloudwatch-logs"
  description = "Capture CloudWatch Logs events for centralized logging"

  event_pattern = jsonencode({
    source      = ["aws.logs"]
    detail-type = ["CloudWatch Logs"]
  })

  tags = var.tags
}

# Target for ECS events
resource "aws_cloudwatch_event_target" "ecs_target" {
  rule      = aws_cloudwatch_event_rule.ecs_events.name
  target_id = "ECSTarget"
  arn       = var.lambda_function_arn
}

# Target for RDS events
resource "aws_cloudwatch_event_target" "rds_target" {
  rule      = aws_cloudwatch_event_rule.rds_events.name
  target_id = "RDSTarget"
  arn       = var.lambda_function_arn
}

# Target for SES events
resource "aws_cloudwatch_event_target" "ses_target" {
  rule      = aws_cloudwatch_event_rule.ses_events.name
  target_id = "SESTarget"
  arn       = var.lambda_function_arn
}

# Target for ElastiCache events
resource "aws_cloudwatch_event_target" "elasticache_target" {
  rule      = aws_cloudwatch_event_rule.elasticache_events.name
  target_id = "ElastiCacheTarget"
  arn       = var.lambda_function_arn
}

# Target for Config events
resource "aws_cloudwatch_event_target" "config_target" {
  rule      = aws_cloudwatch_event_rule.config_events.name
  target_id = "ConfigTarget"
  arn       = var.lambda_function_arn
}

# Target for CloudTrail events
resource "aws_cloudwatch_event_target" "cloudtrail_target" {
  rule      = aws_cloudwatch_event_rule.cloudtrail_events.name
  target_id = "CloudTrailTarget"
  arn       = var.lambda_function_arn
}

# Target for CloudWatch Logs events
resource "aws_cloudwatch_event_target" "cloudwatch_logs_target" {
  rule      = aws_cloudwatch_event_rule.cloudwatch_logs.name
  target_id = "CloudWatchLogsTarget"
  arn       = var.lambda_function_arn
} 