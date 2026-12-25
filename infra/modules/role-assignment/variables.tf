variable "scope" {
  description = "What the role applies to."
  type        = string
}

variable "role_definition_name" {
  description = "The role."
  type        = string
}

variable "principal_id" {
  description = "Who gets the role."
  type        = string
}

variable "principal_type" {
  description = "What kind of principal it is, which spares Azure a look-up; null when it can be a person."
  type        = string
  default     = null
}
