output "vpc_id" {
  value = module.dip_dev.vpc_id
}

output "public_subnet_id" {
  value = module.dip_dev.public_subnet_id
}

output "private_subnet_id" {
  value = module.dip_dev.private_subnet_id
}

output "s3_bucket_name" {
  value = aws_s3_bucket.my_bucket.bucket
}