resource "aws_vpc" "dip" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "dip-vpc"
    }
}


resource "aws_subnet" "dip-subnet-public" {
    vpc_id = aws_vpc.dip.id
    cidr_block = "10.0.1.0/24"
    tags = {
        Name = "dip-subnet-public"
    }
}

resource "aws_subnet" "dip-subnet-private" {
    vpc_id = aws_vpc.dip.id
    cidr_block = "10.0.2.0/24"
    tags = {
        Name = "dip-subnet-private"
    }
}

# Create Security Group
resource "aws_security_group" "dip_sg" {
  name        = "dip-ec2-sg"
  description = "Allow SSH and HTTP"
  vpc_id = aws_vpc.dip.id
  
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "dip-ec2-sg"
  }
}

# Create EC2 Instance
resource "aws_instance" "dip_instance" {
  ami           = "ami-077b05da33b42e8ba"
  instance_type = "t3.micro"

  subnet_id = aws_subnet.dip-subnet-public.id

  vpc_security_group_ids = [
    aws_security_group.dip_sg.id
  ]

  associate_public_ip_address = true

  tags = {
    Name = "dip-instance"
  }
}


resource "aws_instance" "dip_instance_private" {
  ami           = "ami-077b05da33b42e8ba"
  instance_type = "t3.micro"

  subnet_id = aws_subnet.dip-subnet-private.id

  vpc_security_group_ids = [
    aws_security_group.dip_sg.id
  ]

  associate_public_ip_address = false

  tags = {
    Name = "dip-instance-private"
  }
}