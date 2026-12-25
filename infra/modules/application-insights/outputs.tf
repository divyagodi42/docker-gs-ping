output "connection_string" {
  description = "Where an application sends its traces."
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}
