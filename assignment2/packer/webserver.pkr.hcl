packer {
  required_plugins {
    amazon = {
      version = "~> 1.3"
      source  = "github.com/hashicorp/amazon"
    }

    ansible = {
      version = "~> 1.1"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "instance_profile" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "base_ami_id" {
  type = string
}

source "amazon-ebs" "webserver" {
  region        = var.aws_region
  source_ami    = var.base_ami_id
  instance_type = "t3.micro"

  ami_name = "assignment2-webserver-${formatdate("YYYYMMDD-hhmmss", timestamp())}"

  subnet_id                   = var.subnet_id
  security_group_id           = var.security_group_id
  iam_instance_profile        = var.instance_profile
  associate_public_ip_address = true

  communicator  = "ssh"
  ssh_username  = "ec2-user"
  ssh_interface = "session_manager"

  ssh_timeout = "10m"

  tags = {
    Project = "assignment2"
    Name    = "assignment2-golden-ami"
  }

  run_tags = {
    Project = "assignment2"
    Role    = "packer-builder"
  }

  snapshot_tags = {
    Project = "assignment2"
  }
}

build {
  sources = ["source.amazon-ebs.webserver"]

  provisioner "ansible" {
    playbook_file = "assignment2/ansible/bake.yml"
    use_proxy     = false

    inventory_file_template = "{{ .HostAlias }} ansible_host={{ .ID }} ansible_user={{ .User }} ansible_ssh_common_args='-o StrictHostKeyChecking=no -o ProxyCommand=\"sh -c \\\"aws ssm start-session --target %h --document-name AWS-StartSSHSession --parameters portNumber=%p\\\"\"'\n"
  }
}
