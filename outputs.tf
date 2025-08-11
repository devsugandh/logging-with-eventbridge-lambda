output "logging_bucket_name" {
  description = "Name of the centralized logging S3 bucket"
  value       = module.logging_bucket.bucket_name
}

output "logging_bucket_arn" {
  description = "ARN of the centralized logging S3 bucket"
  value       = module.logging_bucket.bucket_arn
}

output "lambda_function_name" {
  description = "Name of the log processing Lambda function"
  value       = module.logging_lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the log processing Lambda function"
  value       = module.logging_lambda.function_arn
}

output "eventbridge_rules" {
  description = "List of EventBridge rules created"
  value       = module.eventbridge_rules.rule_names
}

output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch log group for Lambda"
  value       = module.cloudwatch_logs.log_group_name
} 