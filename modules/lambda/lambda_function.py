import json
import boto3
import os
import gzip
import base64
from datetime import datetime
from typing import Dict, Any

# Initialize AWS clients
s3_client = boto3.client('s3')
cloudwatch_logs = boto3.client('logs')

def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Lambda function to process log events and store them in S3
    """
    try:
        # Get environment variables
        logging_bucket = os.environ['LOGGING_BUCKET']
        environment = os.environ['ENVIRONMENT']
        
        # Generate timestamp for file naming
        timestamp = datetime.utcnow().strftime('%Y/%m/%d/%H')
        
        # Process different types of events
        if 'detail-type' in event:
            # EventBridge event
            event_type = event.get('detail-type', 'unknown')
            source = event.get('source', 'unknown')
            
            # Create S3 key based on event type and timestamp
            s3_key = f"logs/{environment}/{source}/{event_type}/{timestamp}/event-{context.aws_request_id}.json"
            
            # Store the event in S3
            s3_client.put_object(
                Bucket=logging_bucket,
                Key=s3_key,
                Body=json.dumps(event, default=str),
                ContentType='application/json',
                ServerSideEncryption='AES256'
            )
            
        elif 'awslogs' in event:
            # CloudWatch Logs event
            log_data = event['awslogs']['data']
            decoded_data = base64.b64decode(log_data)
            decompressed_data = gzip.decompress(decoded_data)
            log_events = json.loads(decompressed_data)
            
            # Extract log group and stream information
            log_group = log_events.get('logGroup', 'unknown')
            log_stream = log_events.get('logStream', 'unknown')
            
            # Create S3 key for CloudWatch logs
            s3_key = f"logs/{environment}/cloudwatch/{log_group.replace('/', '-')}/{timestamp}/stream-{log_stream}.json"
            
            # Store the log events in S3
            s3_client.put_object(
                Bucket=logging_bucket,
                Key=s3_key,
                Body=json.dumps(log_events, default=str),
                ContentType='application/json',
                ServerSideEncryption='AES256'
            )
            
        else:
            # Generic event
            s3_key = f"logs/{environment}/generic/{timestamp}/event-{context.aws_request_id}.json"
            
            s3_client.put_object(
                Bucket=logging_bucket,
                Key=s3_key,
                Body=json.dumps(event, default=str),
                ContentType='application/json',
                ServerSideEncryption='AES256'
            )
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Log event processed successfully',
                's3_key': s3_key,
                'timestamp': timestamp
            })
        }
        
    except Exception as e:
        print(f"Error processing log event: {str(e)}")
        raise e 