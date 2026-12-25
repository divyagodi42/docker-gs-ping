variable "name" {
  description = "The name of the workspace."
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

variable "retention_in_days" {
  description = "How many days logs are kept."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
