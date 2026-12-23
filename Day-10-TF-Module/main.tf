module "dip_Dev" {
source = "git::https://github.com/Dipesh9585/Terraform-practice.git//day-9-Main_Terraform_Module?ref=main"

  region   = var.region
  vpc_cidr = var.vpc_cidr
  vpc_name = var.vpc_name
  availability_zone1 = var.availability_zone1
  availability_zone2 = var.availability_zone2
  Public_subnet_cidr = var.Public_subnet_cidr
  Private_subnet_cidr = var.Private_subnet_cidr
  subnet_Public_name = var.subnet_Public_name
  subnet_Private_name = var.subnet_Private_name
}

resource "aws_s3_bucket" "my_bucket" {
  bucket_prefix = "dip-xyz-2003"
}