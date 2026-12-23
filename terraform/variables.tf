variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "ap-southeast-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t2.micro"], var.instance_type)
    error_message = "Use t3.micro or t2.micro."
  }
}

variable "server_count" {
  description = "Number of web servers"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "Server count must be between 2 and 4."
  }
}

variable "admin_cidr" {
  description = "Public IPv4 CIDR allowed to SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && endswith(var.admin_cidr, "/32")
    error_message = "Provide one IPv4 address with /32."
  }
}

variable "public_key_path" {
  description = "Path to the SSH public key"
  type        = string
  default     = "~/.ssh/techfest-key.pub"
}