data "http" "my_ip" {
  url = "https://icanhazip.com"
}

locals {
  # Dynamic IP detection (used for SSH security group rules)
  my_ip = "${chomp(data.http.my_ip.response_body)}/32"

  # Resource naming convention (reuse everywhere)
  name_prefix = "${var.env_prefix}-lab12"

  # Common tags
  common_tags = {
    Environment = var.env_prefix
    Project     = "Lab12-Assignment"
    ManagedBy   = "Terraform"
  }

  # Backend servers (add suffix for unique keypairs/instances)
  backend_servers = [
    for idx, s in var.backend_servers : {
      name        = s.name
      suffix      = tostring(idx + 1)
      script_path = s.script_path
    }
  ]
}
