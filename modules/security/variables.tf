variable "vpc_id" {
  type        = string
  description = "VPC ID where security groups will be created"
}

variable "env_prefix" {
  type        = string
  description = "Prefix for resource naming"
}

variable "my_ip" {
  type        = string
  description = "Your public IP in CIDR format (e.g., 1.2.3.4/32)"
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
  default     = {}
}
