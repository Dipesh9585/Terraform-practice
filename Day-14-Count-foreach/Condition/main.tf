locals {
  instance_type = var.environment == "prod" ? "t3.medium" : "t2.micro"
}