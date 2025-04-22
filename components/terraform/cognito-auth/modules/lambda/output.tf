output "lambda_arns" {
  value = {
    for k, fn in aws_lambda_function.cognito_lambdas : k => fn.arn
  }
}
