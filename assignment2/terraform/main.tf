terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "web" {
  name_prefix = "assignment2-web-"
  description = "HTTP access and outbound SSM connectivity"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from test workstation"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.http_source_cidr]
  }

  egress {
    description = "Outbound connectivity"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "assignment2"
  }
}

resource "aws_instance" "web" {
  ami = var.ami_override != "" ? var.ami_override : nonsensitive(
    data.aws_ssm_parameter.al2023.value
  )

  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web.id]
  iam_instance_profile        = var.instance_profile

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name       = "assignment2-webserver"
    Project    = "assignment2"
    Role       = "webserver"
    Deployment = var.deployment_method
  }
}
