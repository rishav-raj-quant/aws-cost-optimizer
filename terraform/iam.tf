# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_role" {
  name        = "${var.resource_prefix}-lambda-role"
  description = "Execution role for AWS Cost Optimizer Lambda. The attached policy is read-only by default."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Granular IAM Policy for scanning and safe action remediations
resource "aws_iam_policy" "lambda_policy" {
  name        = "${var.resource_prefix}-lambda-policy"
  description = "Grants read-only scanner access. Remediation permissions are not attached by default."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # 1. Scanning Permissions (Read-Only)
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVolumes",
          "ec2:DescribeSnapshots",
          "ec2:DescribeAddresses",
          "ec2:DescribeImages",
          "rds:DescribeDBInstances",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeTargetGroups",
          "cloudwatch:GetMetricStatistics"
        ]
        Resource = "*"
      },
      # 3. CloudWatch Logging Permissions
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Bind IAM Policy to the Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}
