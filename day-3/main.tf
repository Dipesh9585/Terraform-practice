# 1. VPC
resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "Dip_vpc"
  }
}

# 2. Public Subnet
resource "aws_subnet" "Dip-pub-subnet" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Dip-pub-subnet"
  }
}

# 3. Private Subnet
resource "aws_subnet" "Dip-pvt-subnet" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Dip-pvt-subnet"
  }
}

# 4. Internet Gateway
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "Dip-igw"
  }
}

# 5. Elastic IP for NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "Dip-nat-eip"
  }
}

# 6. NAT Gateway
resource "aws_nat_gateway" "Dip-nat-gate" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.Dip-pub-subnet.id

  depends_on = [aws_internet_gateway.my_igw]

  tags = {
    Name = "Dip-nat-gate"
  }
}

# 7. Public Route Table
resource "aws_route_table" "Dip-rt-pub" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }

  tags = {
    Name = "Dip-rt-pub"
  }
}

# 8. Private Route Table
resource "aws_route_table" "Dip-rt-pvt" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.Dip-nat-gate.id
  }

  tags = {
    Name = "Dip-rt-pvt"
  }
}

# 9. Public Subnet Association
resource "aws_route_table_association" "pub_subnet_association" {
  subnet_id      = aws_subnet.Dip-pub-subnet.id
  route_table_id = aws_route_table.Dip-rt-pub.id
}

# 10. Private Subnet Association
resource "aws_route_table_association" "pvt_subnet_association" {
  subnet_id      = aws_subnet.Dip-pvt-subnet.id
  route_table_id = aws_route_table.Dip-rt-pvt.id
}

# 11. Security Group
resource "aws_security_group" "Dip-Sg-1" {
  name        = "Dip-Sg-1"
  description = "Security Group created using Terraform"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    description = "SSH access"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Dip-Sg-1"
  }
}

# 12. EC2 Instance
resource "aws_instance" "Dip-Pub-server" {
  ami                         = "ami-00be561c77abfcb70"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.Dip-pub-subnet.id
  vpc_security_group_ids      = [aws_security_group.Dip-Sg-1.id]
  associate_public_ip_address = true

  tags = {
    Name = "Dip-Pub-server"
  }
}
