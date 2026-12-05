variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "instance_profile" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "http_source_cidr" {
  type = string
}

variable "ami_override" {
  type    = string
  default = ""
}

variable "deployment_method" {
  type    = string
  default = "ansible"
}
