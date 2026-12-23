variable "region" {
  description = "AWS region"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "vpc_name" {
  description = "VPC name"
  type        = string
}

variable "availability_zone1" {
  description = "First availability zone"
  type        = string
}

variable "availability_zone2" {
  description = "Second availability zone"
  type        = string
}

variable "Public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
}

variable "Private_subnet_cidr" {
  description = "Private subnet CIDR"
  type        = string
}

variable "subnet_Public_name" {
  description = "Public subnet name"
  type        = string
}

variable "subnet_Private_name" {
  description = "Private subnet name"
  type        = string
}