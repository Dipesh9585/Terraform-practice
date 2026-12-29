
# 1. AWS Provider
provider "aws" {
  region = "us-east-1"
}

# 2. Latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# 3. VPC
resource "aws_vpc" "my_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Remote-Exec-VPC"
  }
}

# 4. Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Remote-Exec-Public-Subnet"
  }
}

# 5. Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "Remote-Exec-IGW"
  }
}

# 6. Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "Remote-Exec-RT"
  }
}

# 7. Route Table Association
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 8. Security Group
resource "aws_security_group" "my_sg" {
  name        = "remote-exec-sg"
  description = "Managed by Terraform"
  vpc_id      = aws_vpc.my_vpc.id

  # Allow SSH
  ingress {
    description = "Allow SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["183.82.125.5/32"]
  }

  # Allow HTTP
  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Remote-Exec-SG"
  }
}

# 9. EC2 Instance
resource "aws_instance" "my_ec2" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  associate_public_ip_address = true
  key_name = "remote-exec-key-2"

  tags = {
    Name = "Remote-Exec-EC2"
  }

  # SSH Connection
  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("${path.module}/remote-exec-key-2.pem")
    host        = self.public_ip
    timeout     = "5m"
  }

  # Remote Exec Provisioner
  provisioner "remote-exec" {
    inline = [
      "sudo dnf update -y",
      "sudo dnf install httpd -y",
      "sudo systemctl start httpd",
      "sudo systemctl enable httpd"
    ]
  }
}

# 10. Output
output "ec2_public_ip" {
  value = aws_instance.my_ec2.public_ip
}
