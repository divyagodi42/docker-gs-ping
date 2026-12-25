variable "name" {
  description = "The name of the Key Vault."
  type        = string
}

variable "location" {
  description = "The Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "The resource group it belongs to."
  type        = string
}

variable "tenant_id" {
  description = "The Microsoft Entra tenant."
  type        = string
}

variable "soft_delete_retention_days" {
  description = "How long deleted secrets can be restored."
  type        = number
  default     = 7
}

variable "public_network_access_enabled" {
  description = "Its public endpoint, with Microsoft Entra sign-in only: off where the environment reaches it through a private endpoint."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
