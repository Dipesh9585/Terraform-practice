# COUNT
resource "terraform_data" "servers" {
  count = var.enable_server ? 3 : 0

  input = "server-${count.index + 1}"
}

# FOR_EACH
resource "terraform_data" "environment" {
  for_each = toset(var.environments)

  input = each.key
}

# CONDITION
locals {
  instance_type = {
    dev  = "t2.micro"
    test = "t3.medium"
    prod = "t3.large"
  }
}