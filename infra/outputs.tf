output "resource_group" {
  description = "The environment’s resource group."
  value       = data.azurerm_resource_group.this.name
}

output "container_app" {
  description = "Its name, for the application pipeline."
  value       = module.container_app["app"].name
}

output "registry" {
  description = "The registry the application’s images go to."
  value       = module.container_registry.login_server
}

output "key_vault" {
  description = "The Key Vault that keeps its secrets."
  value       = module.key_vault.name
}

output "app_url" {
  description = "Where the application answers."
  value       = "https://${local.public_fqdn}"
}

output "app_identity_client_id" {
  description = "The application identity’s client ID."
  value       = module.identity.client_id
}
