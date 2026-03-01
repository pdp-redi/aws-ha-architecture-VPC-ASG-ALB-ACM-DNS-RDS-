variable "aws_region" {
  description = "region name"
  type        = string
  #default     = "ap-south-2"
}

variable "project_name" {
  description = "project name"
  type        = string
  #default = "three-tier-app-asg-ec2-alb-acm-route53-rds-mysql"
}
variable "environment" {
  description = "Testing Environment"
  type        = string
  #default     = "demo"
}

variable "vpc_cidr" {
  description = "vpc cidr block"
  type        = string
  #default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "public subnet cidr block"
  type        = list(string)
  #default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidr" {
  description = "private subnet cidr block"
  type        = list(string)
  #default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "db_subnet_cidr" {
  description = "database subnet cidr block"
  type        = list(string)
  #default     = ["10.0.6.0/24", "10.0.7.0/24"]
}

variable "ec2_ami" {
  description = "ami of ec2 instance"
  type        = string
  #default     = "ami-02774d409be696d81" # ap-south-12 ubuntu 24.04 LTS)
}

variable "instance_type" {
  description = "ec2 instance type"
  type        = string
  #default     = "t3.micro"
}

variable "desired_instance_count" {
  description = "application instance count"
  type        = number
  default     = 2
}

variable "max_instance_count" {
  description = "application instance count"
  type        = number
  default     = 2
}

variable "min_instance_count" {
  description = "application instance count"
  type        = number
  default     = 2
}

variable "db_instance_type" {
  description = "DB instance type"
  type        = string
  #default = "db.t3.medium"
}

variable "db_name" {
  description = "DB name"
  type        = string
  #default = "demodb"
}

variable "db_username" {
  description = "DB username"
  type        = string
  #default = "admin"
}

variable "db_password" {
  description = "DB passowrd"
  type        = string
  sensitive   = true
}
variable "domain_name" {
  description = "domain_name"
  type        = string
  #default     = "google.com" #eg:domain
}