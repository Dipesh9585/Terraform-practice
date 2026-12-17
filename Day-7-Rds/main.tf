resource "aws_vpc" "dip" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "dip-vpc"
    }
}

resource "aws_subnet" "dip_pvt-subnet-1" {
    vpc_id            = aws_vpc.dip.id
    cidr_block        = "10.0.1.0/24"
    availability_zone = "us-west-2a"

    tags = {
        Name = "dip-pvt-subnet-1"
    }
}

resource "aws_subnet" "dip_pvt-subnet-2" {
    vpc_id            = aws_vpc.dip.id
    cidr_block        = "10.0.2.0/24"
    availability_zone = "us-west-2b"

    tags = {
        Name = "dip-pvt-subnet-2"
    }
}

resource "aws_db_subnet_group" "dip_db_subnet_group" {
    name       = "dip-db-subnet-group"
    subnet_ids = [aws_subnet.dip_pvt-subnet-1.id, aws_subnet.dip_pvt-subnet-2.id]

    tags = {
        Name = "dip-db-subnet-group"
    }
}

resource "aws_security_group" "dip_db_sg" {
    name    = "dip-db-sg"
    description = "Security group for dip database"
    vpc_id = aws_vpc.dip.id

    ingress {
        from_port   = 3306
        to_port     = 3306
        protocol    = "tcp"
        cidr_blocks = ["10.0.0.0/16"]
    }

    egress {
        from_port  = 0
        to_port  = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

resource "aws_db_instance" "dip_db_instance" {
    identifier         = "dip-db-instance"
    allocated_storage  = 20
    engine             = "mysql"
    engine_version     = "8.0"
    instance_class     = "db.t3.micro"
    storage_type       = "gp3"
    storage_encrypted   = true
    username           = "admin"
    password           = "Admin123!"
    db_subnet_group_name = aws_db_subnet_group.dip_db_subnet_group.name
    vpc_security_group_ids = [aws_security_group.dip_db_sg.id]
    publicly_accessible = false
    multi_az           = false
    backup_retention_period = 1
    deletion_protection = false
    skip_final_snapshot = true
}

resource "aws_db_instance" "dip-replica-instance" {
    identifier         = "dip-replica-instance"
    allocated_storage  = 20
    engine             = "mysql"
    engine_version     = "8.0"
    instance_class     = "db.t3.micro"
    storage_type       = "gp3"
    storage_encrypted   = true
    username           = "admin"
    password           = "Admin123!"
    db_subnet_group_name = aws_db_subnet_group.dip_db_subnet_group.name
    vpc_security_group_ids = [aws_security_group.dip_db_sg.id]
    publicly_accessible = false
    multi_az           = false
    backup_retention_period = 1
    deletion_protection = false
    skip_final_snapshot = true

}

output "db_instance_endpoint" {
    description = "The endpoint of the RDS instance"
    value = aws_db_instance.dip_db_instance.endpoint
}

output "master_secret_arn" {
    description = "The ARN of the master secret"
    value = aws_db_instance.dip_db_instance.arn
}