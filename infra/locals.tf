locals {
  common_tags = {
    Environment = var.environment
    Project     = "AppGW-VM-Demo"
    ManagedBy   = "Terraform"
  }
}
