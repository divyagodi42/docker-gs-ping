output "id" {
  description = "The resource ID of the container app."
  value       = azurerm_container_app.this.id
}

output "name" {
  description = "The name of the container app."
  value       = azurerm_container_app.this.name
}

output "fqdn" {
  description = "Its public address."
  value       = azurerm_container_app.this.ingress[0].fqdn
}

output "custom_domain_verification_id" {
  description = "What a domain’s asuid TXT record holds, to bind the domain to it."
  value       = azurerm_container_app.this.custom_domain_verification_id
}
