locals {
  instance_config = {
    dev  = "t2.micro"
    test = "t3.medium"
    prod = "t3.large"
  }
}

resource "terraform_data" "environment" {
  input = {
    name          = var.environment
    instance_type = local.instance_config[var.environment]
  }
}