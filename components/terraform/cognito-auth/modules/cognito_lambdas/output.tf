output "lambda_arns" {
  value = {
    for k, fn in aws_lambda_function.cognito_lambdas : k => fn.arn
  }
}

output "mapped_lambdas" {
  value = {
    for k, fn in aws_lambda_function.cognito_lambdas : k => {
      name = fn.function_name
      arn  = fn.arn
    }
  }
}
