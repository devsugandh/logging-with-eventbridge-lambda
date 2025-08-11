# Centralized Logging Architecture with Terraform

This Terraform configuration sets up a centralized logging architecture that captures logs from various AWS services (ECS, RDS, SES, ElastiCache, AWS Config, CloudTrail) and stores them in an S3 bucket for analysis and compliance.

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   AWS Services  │    │  EventBridge    │    │    Lambda       │
│                 │    │     Rules       │    │   Function      │
│ • ECS           │───▶│                 │───▶│                 │
│ • RDS           │    │ • ECS Events    │    │ • Process Logs  │
│ • SES           │    │ • RDS Events    │    │ • Store in S3   │
│ • ElastiCache   │    │ • SES Events    │    │                 │
│ • AWS Config    │    │ • ElastiCache   │    └─────────┬───────┘
│ • CloudTrail    │    │ • Config Events │              │
│ • CloudWatch    │    │ • CloudTrail    │              ▼
└─────────────────┘    │ • CloudWatch    │    ┌─────────────────┐
                       └─────────────────┘    │   S3 Bucket     │
                                              │                 │
                                              │ • Encrypted     │
                                              │ • Versioned     │
                                              │ • Lifecycle     │
                                              │ • Centralized   │
                                              └─────────────────┘
```

## Features

- **Secure S3 Bucket**: Encrypted, versioned, with lifecycle policies and public access blocked
- **EventBridge Rules**: Capture events from multiple AWS services
- **Lambda Function**: Process and store logs in S3 with proper organization
- **CloudWatch Monitoring**: Dashboard and alarms for observability
- **Modular Design**: Reusable Terraform modules following best practices

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with appropriate permissions
- Python 3.9+ (for Lambda function)

## Quick Start

1. **Clone and navigate to the project**:
   ```bash
   cd logging
   ```

2. **Copy the example variables file**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Edit terraform.tfvars** with your specific values:
   ```hcl
   aws_region = "us-east-1"
   environment = "prod"
   logging_bucket_name = "my-company-logs-2024"
   ```

4. **Initialize Terraform**:
   ```bash
   terraform init
   ```

5. **Plan the deployment**:
   ```bash
   terraform plan
   ```

6. **Apply the configuration**:
   ```bash
   terraform apply
   ```

## Module Structure

```
├── main.tf                 # Main Terraform configuration
├── variables.tf            # Input variables
├── outputs.tf              # Output values
├── terraform.tfvars.example # Example variable values
├── README.md               # This file
└── modules/
    ├── s3-bucket/          # S3 bucket with security settings
    ├── lambda/             # Lambda function and IAM roles
    ├── eventbridge/        # EventBridge rules and targets
    └── cloudwatch/         # CloudWatch logs and monitoring
```

## Configuration

### S3 Bucket Features

- **Encryption**: AES256 server-side encryption
- **Versioning**: Enabled for data protection
- **Lifecycle Rules**: Automatic transition to cheaper storage classes
- **Public Access**: Blocked for security
- **Bucket Policy**: Enforces encryption for uploads

### EventBridge Rules

The following EventBridge rules are created to capture events:

- **ECS Events**: Task state changes, service actions, deployment changes
- **RDS Events**: DB instance, cluster, and snapshot events
- **SES Events**: Bounce, complaint, delivery, and send events
- **ElastiCache Events**: Replication group and cache cluster events
- **AWS Config Events**: Rule compliance and configuration changes
- **CloudTrail Events**: API calls via CloudTrail
- **CloudWatch Logs**: Log events from CloudWatch

### Lambda Function

The Lambda function processes incoming events and stores them in S3 with the following structure:

```
s3://bucket-name/
├── logs/
│   └── environment/
│       ├── aws.ecs/
│       ├── aws.rds/
│       ├── aws.ses/
│       ├── aws.elasticache/
│       ├── aws.config/
│       ├── aws.cloudtrail/
│       └── cloudwatch/
│           └── YYYY/MM/DD/HH/
```

### CloudWatch Monitoring

- **Dashboard**: Real-time metrics for Lambda and S3
- **Alarms**: Error rate and duration monitoring
- **Log Groups**: Centralized logging for the Lambda function

## Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region for resources | `us-east-1` |
| `environment` | Environment name | `dev` |
| `logging_bucket_name` | S3 bucket name | `centralized-logs` |
| `lambda_function_name` | Lambda function name | `log-processor` |
| `log_retention_days` | Days to retain logs | `365` |
| `lambda_timeout` | Lambda timeout (seconds) | `300` |
| `lambda_memory_size` | Lambda memory (MB) | `512` |

## Outputs

| Output | Description |
|--------|-------------|
| `logging_bucket_name` | Name of the S3 bucket |
| `logging_bucket_arn` | ARN of the S3 bucket |
| `lambda_function_name` | Name of the Lambda function |
| `lambda_function_arn` | ARN of the Lambda function |
| `eventbridge_rules` | List of EventBridge rules |
| `cloudwatch_log_group_name` | CloudWatch log group name |

## Security Considerations

- All S3 objects are encrypted with AES256
- Public access is blocked on the S3 bucket
- IAM roles follow the principle of least privilege
- Lambda function has minimal required permissions
- EventBridge rules are scoped to specific event types

## Cost Optimization

- S3 lifecycle policies automatically transition data to cheaper storage classes
- Lambda function uses minimal memory and timeout settings
- CloudWatch logs have configurable retention periods
- EventBridge rules are targeted to specific event types

## Troubleshooting

### Common Issues

1. **S3 Bucket Name Already Exists**: Change the `logging_bucket_name` variable
2. **Lambda Function Errors**: Check CloudWatch logs for the Lambda function
3. **EventBridge Rules Not Triggering**: Verify the event patterns match your events

### Monitoring

- Check the CloudWatch dashboard for metrics
- Monitor Lambda function logs in CloudWatch
- Review S3 bucket metrics for storage usage

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with `terraform plan`
5. Submit a pull request

## Support

For support and questions, please contact:
- sugandh@hipster-inc.com
- shashank@hipster-inc.com

## License

This project is licensed under the MIT License. 