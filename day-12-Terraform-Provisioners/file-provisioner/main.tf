
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Get latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Security Group
resource "aws_security_group" "file_sg" {
  name        = "terraform-file-provisioner-sg"
  description = "Allow SSH and HTTP"
  vpc_id      = "vpc-0eb65460295b7ed0c"

  # SSH access
  ingress {
    description = "Allow SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["183.82.125.5/32"]
  }

  # HTTP access
  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound access
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "file_ec2" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = "t3.micro"
  key_name                    = "remote-exec-key-2"
  subnet_id                   = "subnet-04937133f83cd31df"
  vpc_security_group_ids      = [aws_security_group.file_sg.id]
  associate_public_ip_address = true

  # File Provisioner: Copy HTML from local to EC2
  provisioner "file" {
    source      = "${path.module}/index.html"
    destination = "/tmp/index.html"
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
      "sudo dnf install httpd -y",
      "sudo systemctl enable --now httpd",
      "sudo cp /tmp/index.html /var/www/html/index.html",
      "sudo chmod 644 /var/www/html/index.html"
    ]
  }

  tags = {
    Name = "Terraform-File-Provisioner-EC2"
  }
}

# Output Website URL
output "website_url" {
  value = "http://${aws_instance.file_ec2.public_ip}"
}
