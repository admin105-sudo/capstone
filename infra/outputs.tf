
output "resource_group_name" {
  description = "Existing resource group name"
  value       = data.azurerm_resource_group.existing.name
}

output "virtual_network_name" {
  description = "FoundDesk virtual network name"
  value       = azurerm_virtual_network.founddesk.name
}

output "subnet_id" {
  description = "FoundDesk subnet ID"
  value       = azurerm_subnet.founddesk.id
}

output "network_security_group_name" {
  description = "FoundDesk network security group"
  value       = azurerm_network_security_group.founddesk.name
}

output "public_ip_address" {
  description = "FoundDesk VM public IP"
  value       = azurerm_public_ip.founddesk.ip_address
}

output "virtual_machine_name" {
  description = "FoundDesk Linux VM name"
  value       = azurerm_linux_virtual_machine.founddesk.name
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh azureuser@${azurerm_public_ip.founddesk.ip_address}"
}
