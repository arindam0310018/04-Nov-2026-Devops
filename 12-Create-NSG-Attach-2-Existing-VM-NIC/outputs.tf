#############################
# Outputs:-
#############################

####################################
# Network Security Group Outputs:-
####################################

output "nsg_id" { 
    value = azurerm_network_security_group.nsg.id 
    }