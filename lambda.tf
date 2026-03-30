# 1. ECR Repository for Docker Image
resource "aws_ecr_repository" "app_repo" {
  name                 = var.project_name
  image_tag_mutability = "MUTABLE"

  force_delete = true # Allow terraform destroy to delete repo with images

  image_scanning_configuration {
    scan_on_push = true
  }
}

# 2. IAM Role for Lambda
resource "aws_iam_role" "lambda_exec" {
  name = "${var.project_name}-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# Attach basic execution role (CloudWatch logs)
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# 3. AWS Lambda Function
resource "aws_lambda_function" "app" {
  function_name = var.project_name
  role          = aws_iam_role.lambda_exec.arn
  package_type  = "Image"

  # NOTE: Image must be pushed before this resource succeeds!
  image_uri     = "${aws_ecr_repository.app_repo.repository_url}:latest"

  timeout     = 30  # Max 30 seconds for API Gateway/Lambda URL
  memory_size = 1024 # 1024MB RAM ($0 under Free Tier, plenty for standalone Next.js & Prisma)

  environment {
    variables = {
      NODE_ENV        = "production"
      PORT            = "3000"
      DATABASE_URL    = var.database_url
      NEXTAUTH_SECRET = var.nextauth_secret
      # AWS Web Adapter extension override
      AWS_LAMBDA_EXEC_WRAPPER = "/opt/extensions/lambda-adapter"
    }
  }
  
  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic
  ]
}

# 4. Function URL (Public Web Access via HTTPS)
resource "aws_lambda_function_url" "app_url" {
  function_name      = aws_lambda_function.app.function_name
  authorization_type = "NONE" # Public API

  cors {
    allow_credentials = true
    allow_origins     = ["*"]
    allow_methods     = ["*"]
    allow_headers     = ["date", "keep-alive"]
    expose_headers    = ["keep-alive", "date"]
    max_age           = 86400
  }
}

# 5. Resource Policy to allow Public Access to Function URL
resource "aws_lambda_permission" "allow_public_url" {
  statement_id           = "AllowPublicFunctionUrlInvoke"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.app.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}
