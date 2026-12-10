############################
# Terraform Versions
# Provider Versions
# Backend Tfstate Configuration
############################

terraform {

  required_version = ">= 1.5.0"
  
  backend "azurerm" {
    resource_group_name  = "AM_Production_Storage"
    storage_account_name = "amprodtfstate"
    container_name       = "tfstate"
    key                  = "mgmt-Infra/nsg.tfstate"

    use_azuread_auth     = true
  }

  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = ">=4.0"
    }

  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
