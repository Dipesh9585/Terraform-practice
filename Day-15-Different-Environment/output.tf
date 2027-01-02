output "servers" {
  value = terraform_data.servers[*].output
}

output "environments" {
  value = {
    for key, value in terraform_data.environment :
    key => value.output
  }
}

output "instance_types" {
  value = local.instance_type
}