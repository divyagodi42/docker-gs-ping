# A Container Registry without its admin account, with an identity of its own.
resource "azurerm_container_registry" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  admin_enabled       = false
  tags                = var.tags

  # Pushes and pulls come over its public endpoint, with Microsoft Entra sign-in only: no admin
  # account, and no pull without a sign-in.
  public_network_access_enabled = var.public_network_access_enabled

  # An identity of its own, which holds no role until you give it one.
  identity {
    type = "SystemAssigned"
  }
}
