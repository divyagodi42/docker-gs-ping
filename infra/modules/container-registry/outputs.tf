output "id" {
  description = "The resource ID of the registry."
  value       = azurerm_container_registry.this.id
}

output "login_server" {
  description = "The address images are pushed to and pulled from."
  value       = azurerm_container_registry.this.login_server
}
