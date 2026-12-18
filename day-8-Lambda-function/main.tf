
# 1. LAMBDA FUNCTION


resource "aws_lambda_function" "dip_lambda_function" {
  function_name = "dip-lambda-function"
  role          = aws_iam_role.dip_lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.12"

  filename = "lambda_function.zip"

  source_code_hash = filebase64sha256("lambda_function.zip")
}



# 2. LAMBDA IAM ROLE


resource "aws_iam_role" "dip_lambda_role" {
  name = "dip-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "lambda.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}


# 3. LAMBDA IAM POLICY

resource "aws_iam_policy" "dip_lambda_policy" {
  name = "dip-lambda-policy"
  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "*"
      }
    ]
  })
}


# 4. ATTACH POLICY TO LAMBDA ROLE

resource "aws_iam_role_policy_attachment" "lambda_attachment" {
  role       = aws_iam_role.dip_lambda_role.name
  policy_arn = aws_iam_policy.dip_lambda_policy.arn
}


# 5. EVENTBRIDGE SCHEDULER IAM ROLE

resource "aws_iam_role" "scheduler_role" {
  name = "scheduler-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "scheduler.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}


# 6. SCHEDULER IAM POLICY

resource "aws_iam_policy" "scheduler_policy" {
  name = "scheduler-policy"
  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "lambda:InvokeFunction"
        ]

        Resource = aws_lambda_function.dip_lambda_function.arn
      }
    ]
  })
}


# 7. ATTACH POLICY TO SCHEDULER ROLE

resource "aws_iam_role_policy_attachment" "scheduler_attachment" {
  role       = aws_iam_role.scheduler_role.name
  policy_arn = aws_iam_policy.scheduler_policy.arn
}


# 8. EVENTBRIDGE SCHEDULER

resource "aws_scheduler_schedule" "job" {
  name                = "dip-scheduler-job"
  description         = "Scheduler job to invoke Lambda function"
  schedule_expression = "rate(3 minutes)"
  flexible_time_window {
    mode = "OFF"
  }

  target {

    arn      = aws_lambda_function.dip_lambda_function.arn
    role_arn = aws_iam_role.scheduler_role.arn
  }

  depends_on = [
    aws_iam_role_policy_attachment.scheduler_attachment
  ]
}


# 9. CREATE NEW S3 BUCKET

resource "aws_s3_bucket" "dip_s3_bucket_west2" {
  bucket = "my-eventbridge-bucket-dipesh-usw2-545829658421"

  tags = {
    Name        = "Dipesh-S3-Bucket"
    Environment = "Dev"
  }
}
# 10. ENABLE EVENTBRIDGE NOTIFICATION

resource "aws_s3_bucket_notification" "s3_notification" {
  bucket      = aws_s3_bucket.dip_s3_bucket_west2.id
  eventbridge = true
}

# 11. CREATE EVENTBRIDGE RULE

resource "aws_cloudwatch_event_rule" "s3_event_rule" {
  name        = "dip-s3-event-rule"
  description = "Trigger Lambda when file is uploaded to S3"

  event_pattern = jsonencode({
    source = ["aws.s3"]

    detail-type = ["Object Created"]
    detail = {
      bucket = {
        name = [
          aws_s3_bucket.dip_s3_bucket_west2.id
        ]
      }
    }
  })

  depends_on = [
    aws_s3_bucket_notification.s3_notification
  ]
}

# 12. EVENTBRIDGE TARGET

resource "aws_cloudwatch_event_target" "s3_lambda_target" {
  rule      = aws_cloudwatch_event_rule.s3_event_rule.name
  target_id = "Dipesh-Lambda-Target"
  arn       = aws_lambda_function.dip_lambda_function.arn

  depends_on = [
    aws_lambda_permission.allow_s3_eventbridge
  ]
}


# 13. LAMBDA PERMISSION

resource "aws_lambda_permission" "allow_s3_eventbridge" {
  statement_id  = "AllowExecutionFromS3EventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.dip_lambda_function.function_name
  principal     = "events.amazonaws.com"

  source_arn = aws_cloudwatch_event_rule.s3_event_rule.arn
}

