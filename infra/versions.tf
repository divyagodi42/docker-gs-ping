terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.81.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }

  # Each environment's own state in an Azure storage account; the pipeline passes its names with
  # -backend-config.
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  # The pipeline signs in with OpenID Connect: no client secret anywhere.
  use_oidc            = true
  storage_use_azuread = true
  # Azure services are registered once, by someone with rights on the subscription: a pipeline with
  # rights on one resource group could not do it, and one with more does not need to.
  resource_provider_registrations = "none"
}
