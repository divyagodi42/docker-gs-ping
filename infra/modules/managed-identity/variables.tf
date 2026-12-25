variable "name" {
  description = "The name of the identity."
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

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
