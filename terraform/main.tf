# Create an SQS Queue
resource "aws_sqs_queue" "notification_queue" {
  # Naming convention is good practice
  name = "splunk-export-notifications"

  # Basic settings
  delay_seconds       = 0
  max_message_size    = 262144 # 256 KB
  message_retention_seconds = 345600 # 4 days
  receive_wait_time_seconds = 0
}

# ------------------------------------

# Create an S3 Bucket
resource "aws_s3_bucket" "event_bucket" {
  # Bucket names must be globally unique
  bucket = "splunk-export"

  # Recommended best practice to force destruction if it has contents
  # In a real environment, you'd be more careful with this.
  force_destroy = true
}

resource "aws_s3_bucket" "vector_event_bucket" {
  # Bucket names must be globally unique
  bucket = "vector-export"

  # Recommended best practice to force destruction if it has contents
  # In a real environment, you'd be more careful with this.
  force_destroy = true
}
# ------------------------------------

# IMPORTANT: Grant S3 permission to publish to the SQS queue
# S3 service principal is "s3.amazonaws.com"
resource "aws_sqs_queue_policy" "sqs_policy" {
  queue_url = aws_sqs_queue.notification_queue.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "s3.amazonaws.com"
        },
        Action = "sqs:SendMessage",
        Resource = aws_sqs_queue.notification_queue.arn,
        Condition = {
          ArnLike = {
            # Restrict to only the specific S3 bucket
            "aws:SourceArn" = aws_s3_bucket.event_bucket.arn
          }
        }
      }
    ]
  })
}

# ------------------------------------

# Configure the S3 Bucket Notification
resource "aws_s3_bucket_notification" "s3_to_sqs_notification" {
  bucket = aws_s3_bucket.event_bucket.id

  # Defines the notification settings
  queue {
    # Send object-created events in the /detect/* path
    events = ["s3:ObjectCreated:*"]
    filter_prefix = "detect/"
    # The ARN of the queue
    queue_arn = aws_sqs_queue.notification_queue.arn
  }
}

# ------------------------------------

# Output the names and ARNs for easy reference
output "sqs_queue_url" {
  value = aws_sqs_queue.notification_queue.id
}

output "s3_bucket_name" {
  value = aws_s3_bucket.event_bucket.id
}
