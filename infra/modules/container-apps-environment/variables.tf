variable "name" {
  description = "The name of the environment."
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

variable "log_analytics_workspace_id" {
  description = "The workspace its logs go to."
  type        = string
}

variable "infrastructure_subnet_id" {
  description = "The subnet its apps run in, when it joins a network: they then reach private endpoints."
  type        = string
  default     = null
}

variable "infrastructure_resource_group_name" {
  description = "The resource group Azure creates for its network parts, when it joins a network."
  type        = string
  default     = null
}

variable "zone_redundant" {
  description = "Span availability zones: it needs a network."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
