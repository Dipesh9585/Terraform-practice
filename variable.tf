variable "Vpc_cidr_block" {
  default = "10.0.0.0/16"
  type    = string
}

variable "Vpc_tag" {
  default = "Dip_vpc"
  type    = string
}

variable "Dip-pub-subnet" {
  default = "10.0.0.0/24"
  type    = string
}

variable "availability_zone" {
  default = "us-east-1a"
  type    = string
}

variable "tag1" {
  default = "Dip-pub-subnet"
  type    = string
}

variable "Dip-pvt-subnet" {
  default = "10.0.1.0/24"
  type    = string
}

variable "tag2" {
  default = "Dip-pvt-subnet"
  type    = string
}

variable "tag3" {
  default = "Dip-igw"
  type    = string
}

variable "elastic_ip_domain" {
  default = "vpc"
  type    = string
}

variable "tag4" {
  default = "Dip-nat-eip"
  type    = string
}

variable "public-subnet-cidr" {
  default = "10.0.0.0/24"
  type    = string
}

variable "tag5" {
  default = "Dip-rt-pub"
  type    = string
}

variable "private-subnet-cidr" {
  default = "0.0.0.0/0"
  type    = string
}

variable "tag6" {
  default = "Dip-rt-pvt"
  type    = string
}

variable "security_group_name" {
  default = "Dip-Sg-1"
  type    = string
}

variable "description" {
  default = "Security Group created using Terraform"
  type    = string
}

variable "description1" {
  default = "SSH access"
  type    = string
}

variable "protocol" {
  default = "tcp"
  type    = string
}

variable "from_port" {
  default = 22
  type    = number
}

variable "to_port" {
  default = 22
  type    = number
}

variable "cidr_blocks" {
  default = ["0.0.0.0/0"]
  type    = list(string)
}

variable "protocol1" {
  default = "-1"
  type    = string
}

variable "tag7" {
  default = "Dip-Sg-1"
  type    = string
}

variable "ami_id" {
  default = "ami-00be561c77abfcb70"
  type    = string
}

variable "instance_type" {
  default = "t3.micro"
  type    = string
}

variable "tag8" {
  default = "public-server"
  type    = string
}