output "event_bus_arn" {
  description = "ARN of the EventBridge bus"
  value       = aws_cloudwatch_event_bus.logging_bus.arn
}

output "event_bus_name" {
  description = "Name of the EventBridge bus"
  value       = aws_cloudwatch_event_bus.logging_bus.name
}

output "rule_names" {
  description = "Names of all EventBridge rules"
  value = [
    aws_cloudwatch_event_rule.ecs_events.name,
    aws_cloudwatch_event_rule.rds_events.name,
    aws_cloudwatch_event_rule.ses_events.name,
    aws_cloudwatch_event_rule.elasticache_events.name,
    aws_cloudwatch_event_rule.config_events.name,
    aws_cloudwatch_event_rule.cloudtrail_events.name,
    aws_cloudwatch_event_rule.cloudwatch_logs.name
  ]
}

output "rule_arns" {
  description = "ARNs of all EventBridge rules"
  value = [
    aws_cloudwatch_event_rule.ecs_events.arn,
    aws_cloudwatch_event_rule.rds_events.arn,
    aws_cloudwatch_event_rule.ses_events.arn,
    aws_cloudwatch_event_rule.elasticache_events.arn,
    aws_cloudwatch_event_rule.config_events.arn,
    aws_cloudwatch_event_rule.cloudtrail_events.arn,
    aws_cloudwatch_event_rule.cloudwatch_logs.arn
  ]
} 