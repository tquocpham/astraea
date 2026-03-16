resource "aws_sns_topic" "budget_alert" {
  name = "${var.bucket_name}-budget-alert"
}

resource "aws_sns_topic_policy" "budget_alert" {
  arn = aws_sns_topic.budget_alert.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "budgets.amazonaws.com" }
      Action    = "SNS:Publish"
      Resource  = aws_sns_topic.budget_alert.arn
    }]
  })
}

resource "aws_sns_topic_subscription" "budget_alert_email" {
  topic_arn = aws_sns_topic.budget_alert.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_budgets_budget" "website" {
  name         = "${var.bucket_name}-monthly-budget"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # Scope to only resources tagged with this project
  cost_filter {
    name   = "TagKeyValue"
    values = ["user:Project$${var.project_tag}"]
  }

  # 80% warning — email only
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_sns_topic_arns  = [aws_sns_topic.budget_alert.arn]
  }

  # 100% hard cap — email + disable CloudFront via IAM action
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_sns_topic_arns  = [aws_sns_topic.budget_alert.arn]
  }
}

# IAM role that Budgets assumes to disable CloudFront
resource "aws_iam_role" "budget_enforcer" {
  name = "${var.bucket_name}-budget-enforcer"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "budgets.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "budget_enforcer" {
  role = aws_iam_role.budget_enforcer.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "cloudfront:UpdateDistribution"
      Resource = aws_cloudfront_distribution.website.arn
    }]
  })
}

resource "aws_budgets_budget_action" "disable_cloudfront" {
  budget_name       = aws_budgets_budget.website.name
  action_type       = "APPLY_IAM_POLICY"
  approval_model    = "AUTOMATIC"
  notification_type = "ACTUAL"

  action_threshold {
    action_threshold_type  = "PERCENTAGE"
    action_threshold_value = 100
  }

  definition {
    iam_action_definition {
      policy_arn = aws_iam_policy.disable_cloudfront.arn
      roles      = [aws_iam_role.budget_enforcer.name]
    }
  }

  subscriber {
    address           = var.alert_email
    subscription_type = "EMAIL"
  }

  execution_role_arn = aws_iam_role.budget_enforcer.arn
}

# Policy that denies all CloudFront access — applied when budget is breached
resource "aws_iam_policy" "disable_cloudfront" {
  name = "${var.bucket_name}-disable-cloudfront"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Deny"
      Action   = "cloudfront:*"
      Resource = aws_cloudfront_distribution.website.arn
    }]
  })
}
