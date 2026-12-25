output "id" {
  description = "The resource ID of the identity."
  value       = azurerm_user_assigned_identity.this.id
}

output "name" {
  description = "The name of the identity."
  value       = azurerm_user_assigned_identity.this.name
}

output "principal_id" {
  description = "Who the identity is, for role assignments."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "client_id" {
  description = "Its client ID, for an application’s Azure SDKs."
  value       = azurerm_user_assigned_identity.this.client_id
}
