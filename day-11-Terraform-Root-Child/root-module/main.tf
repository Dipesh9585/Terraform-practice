# Call Child Module

module "dip_dev" {
  source = "../child-module"

  region   = "us-east-1"
  vpc_cidr = "10.0.0.0/16"
  vpc_name = "dip-vpc"

  public_subnet_cidr  = "10.0.0.0/24"
  private_subnet_cidr = "10.0.1.0/24"

  availability_zone1 = "us-east-1a"
  availability_zone2 = "us-east-1b"
}

# Create S3 Bucket from Root Module

resource "aws_s3_bucket" "my_bucket" {
  bucket_prefix = "dip-xyz-2003-"
}