# A Container Apps environment, in a network when given one.
resource "azurerm_container_app_environment" "this" {
  name                               = var.name
  location                           = var.location
  resource_group_name                = var.resource_group_name
  log_analytics_workspace_id         = var.log_analytics_workspace_id
  infrastructure_subnet_id           = var.infrastructure_subnet_id
  infrastructure_resource_group_name = var.infrastructure_resource_group_name
  zone_redundancy_enabled            = var.infrastructure_subnet_id == null ? null : var.zone_redundant
  tags                               = var.tags

  dynamic "workload_profile" {
    for_each = var.infrastructure_subnet_id == null ? [] : [1]
    content {
      name                  = "Consumption"
      workload_profile_type = "Consumption"
    }
  }
}
