###############################
# Data Block :-
# 1. Resource Group
# 2. Network Interface Card (NIC) 
###############################

data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

data "azurerm_network_interface" "azmgmt-nic" {
  name                = var.azmgmt_nic_name
  resource_group_name = data.azurerm_resource_group.rg.name
}