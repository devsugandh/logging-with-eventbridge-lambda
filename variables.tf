variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "logging_bucket_name" {
  description = "Name of the S3 bucket for centralized logging"
  type        = string
  default     = "centralized-logs"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function for log processing"
  type        = string
  default     = "log-processor"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "CentralizedLogging"
    ManagedBy   = "Terraform"
    Environment = "dev"
  }
}

variable "log_retention_days" {
  description = "Number of days to retain logs in S3"
  type        = number
  default     = 365
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 300
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 512
} 