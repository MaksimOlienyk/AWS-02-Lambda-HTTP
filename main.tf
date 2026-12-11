resource "aws_iam_role" "lambda" {
  name_prefix = "lab02-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${aws_iam_role.lambda.name}"
  retention_in_days = 3
}
resource "aws_iam_role_policy" "logs" {
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.lambda.arn}:*"
    }]
  })
}
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/handler.py"
  output_path = "${path.module}/.terraform/handler.zip"
}
resource "aws_lambda_function" "lab" {
  function_name    = aws_iam_role.lambda.name
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  handler          = "handler.handler"
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  depends_on       = [aws_iam_role_policy.logs]
}

resource "aws_apigatewayv2_api" "lab" {
  name          = "lab02-status"
  protocol_type = "HTTP"
}
resource "aws_apigatewayv2_integration" "lab" {
  api_id                 = aws_apigatewayv2_api.lab.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.lab.invoke_arn
  payload_format_version = "2.0"
}
resource "aws_apigatewayv2_route" "status" {
  api_id    = aws_apigatewayv2_api.lab.id
  route_key = "GET /status"
  target    = "integrations/${aws_apigatewayv2_integration.lab.id}"
}
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.lab.id
  name        = "$default"
  auto_deploy = true
  depends_on  = [aws_apigatewayv2_route.status]
}
resource "aws_lambda_permission" "gateway" {
  statement_id  = "AllowStatusFromGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lab.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.lab.execution_arn}/*/GET/status"
}
output "url" {
  value = "${aws_apigatewayv2_api.lab.api_endpoint}/status"
}
