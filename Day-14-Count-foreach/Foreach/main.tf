variable "environments" {
  default = ["dev", "test", "prod"]
}

resource "terraform_data" "environment" {
  for_each = toset(var.environments)

  input = each.key
}