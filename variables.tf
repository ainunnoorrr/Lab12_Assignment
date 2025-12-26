variable "vpc_cidr_block" {
  type        = string
  description = "CIDR block for the VPC (e.g., 10.0.0.0/16)"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "vpc_cidr_block must be a valid CIDR block (e.g., 10.0.0.0/16)."
  }
}

variable "subnet_cidr_block" {
  type        = string
  description = "CIDR block for the public subnet (e.g., 10.0.10.0/24)"

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr_block))
    error_message = "subnet_cidr_block must be a valid CIDR block (e.g., 10.0.10.0/24)."
  }
}

variable "availability_zone" {
  type        = string
  description = "AWS availability zone (e.g., me-central-1a)"
}

variable "env_prefix" {
  type        = string
  description = "Environment prefix for naming resources"
  default     = "prod"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "public_key" {
  type        = string
  description = "Path to your public SSH key (e.g., C:/Users/Dell/.ssh/id_ed25519.pub)"
}

variable "private_key" {
  type        = string
  description = "Path to your private SSH key (e.g., C:/Users/Dell/.ssh/id_ed25519)"
}

variable "backend_servers" {
  type = list(object({
    name        = string
    script_path = string
  }))
  description = "Backend servers configuration (name + script_path)"
}
