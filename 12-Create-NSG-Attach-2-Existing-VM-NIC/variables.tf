####################
# All Variables:-
####################

#######################################################
# Subscription, Resource Group Name and Location :-
#######################################################

variable "subscription_id" {
   description = "Subscription ID where the Key Vault and Private Endpoint will be created."
   type = string 
  }

variable "resource_group_name" { 
  type = string 
  }

variable "location" { 
  description = "Azure region."
  type = string
  default = "switzerlandnorth" 
  }

################
# Network :-
################

variable "azmgmt_nic_name" { 
  type = string 
  }

# ##############
# # VM:-
# ##############


variable "vm_name" { 
  type = string  
  }

########
# NSG:-
########

variable "rdp_source_cidr" { 
  type = string 
  }

###############
# Tags :-
###############

variable "tags" {
  type = map(string)
  default = { 
    Business-Unit         = "BIL Suisse IT"
    Data-Classification   = "General"
    Environment           = "Production" 
    Managed-By            = "Terraform"
    Onwer                 = "Arindam Mitra" 
    Workload              = "Windows-Server" 
    }
}



