# Optional: make the cloud computer with code (Terraform) and not with clicks in the AWS console.
# It makes the same computer as cloud/AWS_DEPLOY.md, part 2:
#   one EC2 computer (Ubuntu 24.04, 30 GiB disk) and one firewall rule (SSH from your IP address only).
# Port 6080 stays closed. Open the browser view through the SSH tunnel.
#
# Use:   terraform init
#        terraform apply -var "my_ip=<your public IP>" -var "key_name=robotics-key"
#        terraform destroy          (removes the computer: do this after the demo)
# Rules: do not put AWS access keys in this file. Do not put *.tfstate files in GitHub.
# Status: the syntax was checked with "terraform fmt". "terraform apply" was not run by the group.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "region" {
  description = "AWS region. Use one region for all work."
  default     = "eu-west-1"
}

variable "my_ip" {
  description = "Your public IP address (find it at a 'what is my IP' web page). Only this address can use SSH."
}

variable "key_name" {
  description = "Name of an EC2 key pair that exists in the region (for example robotics-key)."
}

variable "instance_type" {
  description = "m7i-flex.large = 2 CPUs, 8 GB. Free tier for accounts made on or after 15 July 2025."
  default     = "m7i-flex.large"
}

provider "aws" {
  region = var.region
}

# The newest Ubuntu 24.04 image from Canonical (the company that makes Ubuntu)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# Firewall: SSH from one IP address. No other port is open.
resource "aws_security_group" "robotics_sim" {
  name        = "robotics-sim"
  description = "SSH from one IP address only. The browser view uses the SSH tunnel."

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

  egress {
    description = "The computer can download software"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "robotics_sim" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.robotics_sim.id]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name = "robotics-sim"
  }
}

output "ssh_command_with_tunnel" {
  description = "Connect, with the tunnel for the browser view"
  value       = "ssh -i ~/.ssh/${var.key_name}.pem -L 6080:localhost:6080 ubuntu@${aws_instance.robotics_sim.public_ip}"
}
