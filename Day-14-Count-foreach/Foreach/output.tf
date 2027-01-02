output "environment_names" {
  value = {
    for key, value in terraform_data.environment :
    key => value.output
  }
}