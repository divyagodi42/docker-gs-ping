locals {
  region_code = lookup({ southindia = "ins" }, var.location, var.location)
  tags = merge(var.tags, {
    application = var.name
    environment = var.environment
    managed-by  = "terraform"
  })
  # One per service; the first is the public one.
  apps        = ["app"]
  public_fqdn = module.container_app[local.apps[0]].fqdn
}

data "azurerm_client_config" "current" {}

# The environment's resource group, made before the first run with the pipeline's roles on it.
data "azurerm_resource_group" "this" {
  name = "rg-docker-gs-pi-${var.environment}-${local.region_code}-001"
}

# Created here before: kept, and only read from now on.
removed {
  from = module.resource_group

  lifecycle {
    destroy = false
  }
}

module "log_analytics" {
  source = "./modules/log-analytics"

  name                = "log-docker-gs-pi-${var.environment}-${local.region_code}-001"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.this.name
  tags                = local.tags
}

module "application_insights" {
  source = "./modules/application-insights"

  name                = "appi-docker-gs-pi-${var.environment}-${local.region_code}-001"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.this.name
  workspace_id        = module.log_analytics.id
  tags                = local.tags
}

# The application’s identity: it pulls images and reads secrets without passwords.
module "identity" {
  source = "./modules/managed-identity"

  name                = "id-docker-gs-pi-${var.environment}-${local.region_code}-001"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.this.name
  tags                = local.tags
}

module "key_vault" {
  source = "./modules/key-vault"

  name                = "kv-${trim(substr("docker-gs-pi", 0, max(3, 15 - length(trim(substr(var.environment, 0, 8), "-_.")) - length(local.region_code))), "-_.")}-${trim(substr(var.environment, 0, 8), "-_.")}-${local.region_code}-001"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = local.tags
}

module "app_secrets" {
  source = "./modules/role-assignment"

  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.identity.principal_id
}

# Lets this deployment write the secrets services issue.
module "deployer_secrets" {
  source = "./modules/role-assignment"

  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

module "container_registry" {
  source = "./modules/container-registry"

  name                = "crdockergspi${replace(var.environment, "-", "")}${local.region_code}001"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.this.name
  sku                 = var.registry_sku
  tags                = local.tags
}

# The application’s identity pulls its images from the registry.
module "registry_pull" {
  source = "./modules/role-assignment"

  scope                = module.container_registry.id
  role_definition_name = "AcrPull"
  principal_id         = module.identity.principal_id
}

module "container_apps_environment" {
  source = "./modules/container-apps-environment"

  name                       = "cae-docker-gs-pi-${var.environment}-${local.region_code}-001"
  location                   = var.location
  resource_group_name        = data.azurerm_resource_group.this.name
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.tags
}

# One container app per service; the first is the public one.
module "container_app" {
  source   = "./modules/container-app"
  for_each = toset(local.apps)

  name                                   = length(local.apps) > 1 ? "ca-${trim(substr(trim(substr("docker-gs-pi", 0, max(3, 23 - length(trim(substr(var.environment, 0, 12), "-_.")) - length(local.region_code) - length("-${each.key}"))), "-_."), 0, max(1, 23 - length(trim(substr(var.environment, 0, 12), "-_.")) - length(local.region_code))), "-_.")}-${trim(substr(var.environment, 0, 12), "-_.")}-${local.region_code}-001" : "ca-${trim(substr("docker-gs-pi", 0, max(3, 23 - length(trim(substr(var.environment, 0, 16), "-_.")) - length(local.region_code))), "-_.")}-${trim(substr(var.environment, 0, 16), "-_.")}-${local.region_code}-001"
  container_name                         = each.key
  environment_id                         = module.container_apps_environment.id
  resource_group_name                    = data.azurerm_resource_group.this.name
  registry_server                        = module.container_registry.login_server
  identity_id                            = module.identity.id
  identity_client_id                     = module.identity.client_id
  application_insights_connection_string = module.application_insights.connection_string
  image                                  = var.image
  container_port                         = var.container_port
  cpu                                    = var.app_cpu
  memory                                 = var.app_memory
  min_replicas                           = var.min_replicas
  max_replicas                           = var.max_replicas
  tags                                   = local.tags

  depends_on = [
    module.registry_pull,
    module.app_secrets,
  ]
}

# The environment’s budget: 0 creates none (some subscription offers have no budgets).
module "budget" {
  source = "./modules/budget"
  count  = var.monthly_budget > 0 ? 1 : 0

  name              = "docker-gs-pi-${var.environment}-${local.region_code}-001"
  resource_group_id = data.azurerm_resource_group.this.id
  amount            = var.monthly_budget
  alert_emails      = var.budget_alert_emails
}
