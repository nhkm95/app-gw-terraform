terraform {
  required_version = ">= 1.5.0"
  
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstateXXXXX"  # Replace with unique name
    container_name       = "tfstate"
    key                  = "infra/terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}