resource "aws_vpc" "dip" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "dip-vpc"
    }
}

resource "aws_subnet" "dip-subnet-public" {
    vpc_id = aws_vpc.dip.id
    availability_zone = "us-east-1a"
    cidr_block = "10.0.0.0/24"
    tags = {
        Name = "dip-subnet-public"
    }
}

resource "aws_subnet" "dip-subnet-private" {
    vpc_id = aws_vpc.dip.id
    availability_zone = "us-east-1b"
    cidr_block = "10.0.1.0/24"
    tags = {
        Name = "dip-subnet-private"
    }
}

