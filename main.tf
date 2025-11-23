provider "aws" {
  region = "ap-south-1"
}

# Get default VPC and subnet automatically
data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "default" {
  filter {
    name   = "availability-zone"
    values = ["ap-south-1a"]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}


# Use existing security group created earlier
data "aws_security_group" "terraform_sg" {
  filter {
    name   = "group-name"
    values = ["default"]
  }
}

# EC2 Instance Resource
resource "aws_instance" "myec2_new3" {
  ami                    = "ami-0dee22c13ea7a9a67"   # Amazon Linux 2 (ap-south-1)
  instance_type          = "t3.micro"
  key_name               = "terraform-key"
  subnet_id              = data.aws_subnet.default.id
  vpc_security_group_ids = [data.aws_security_group.terraform_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y git
              cd /home/ec2-user
              git clone https://github.com/NIMISHAM2305/myrepo_spcm.git
              EOF

  tags = {
    Name = "Terraform-EC2"
  }
}
