# A Key Vault with Azure RBAC and purge protection.
resource "azurerm_key_vault" "this" {
  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = true
  soft_delete_retention_days = var.soft_delete_retention_days
  tags                       = var.tags

  # Where the environment has a private endpoint to it, everything reaches it there: the apps, and
  # the pipeline that writes the secrets services issue, on runners in the network. Elsewhere its
  # public endpoint stays open, with Microsoft Entra sign-in only.
  public_network_access_enabled = var.public_network_access_enabled

  network_acls {
    default_action = var.public_network_access_enabled ? "Allow" : "Deny"
    bypass         = "None"
  }
}
