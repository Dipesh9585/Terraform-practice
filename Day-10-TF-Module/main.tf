module "dip_Dev" {
source = "git::https://github.com/Dipesh9585/Terraform-practice.git//day-9-Main_Terraform_Module?ref=main"

  region   = "us-east-1"
  vpc_cidr = "10.0.0.0/16"
  vpc_name = "dip_Vpc"
  availability_zone1 = "us-east-1a"
  availability_zone2 = "us-east-1b"
  Public_subnet_cidr = "10.0.0.0/24"
  Private_subnet_cidr = "10.0.1.0/24"
  subnet_Public_name = "dip-pub-Subnet"
  subnet_Private_name = "dip-pvt-Subnet"
}
provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket_prefix = "dip-xyz-2003"
}