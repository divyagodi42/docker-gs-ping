variable "name" {
  description = "The name of the registry."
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

variable "sku" {
  description = "The registry’s tier."
  type        = string
}

variable "public_network_access_enabled" {
  description = "Its public endpoint, which pushes and pulls come over, with Microsoft Entra sign-in only. Close it only for a registry reached through a private endpoint, which the Premium tier has."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
