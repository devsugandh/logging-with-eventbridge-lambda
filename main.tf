terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# S3 bucket for centralized logging
module "logging_bucket" {
  source = "./modules/s3-bucket"
  
  bucket_name = var.logging_bucket_name
  environment = var.environment
  log_retention_days = var.log_retention_days
  tags        = var.tags
}

# Lambda function for processing logs
module "logging_lambda" {
  source = "./modules/lambda"
  
  function_name = var.lambda_function_name
  environment   = var.environment
  logging_bucket_arn = module.logging_bucket.bucket_arn
  logging_bucket_name = module.logging_bucket.bucket_name
  timeout = var.lambda_timeout
  memory_size = var.lambda_memory_size
  tags          = var.tags
}

# EventBridge rules for different services
module "eventbridge_rules" {
  source = "./modules/eventbridge"
  
  lambda_function_arn = module.logging_lambda.function_arn
  lambda_function_name = module.logging_lambda.function_name
  environment = var.environment
  tags        = var.tags
}

# CloudWatch log groups for Lambda
module "cloudwatch_logs" {
  source = "./modules/cloudwatch"
  
  lambda_function_name = module.logging_lambda.function_name
  logging_bucket_name = module.logging_bucket.bucket_name
  environment = var.environment
  tags        = var.tags
} 