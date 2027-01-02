output "server_names" {
  value = terraform_data.servers[*].output
}