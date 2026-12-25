variable "name" {
  description = "The name of the budget."
  type        = string
}

variable "resource_group_id" {
  description = "The resource group whose costs it counts."
  type        = string
}

variable "amount" {
  description = "The monthly budget, in the subscription’s billing currency (the estimate is in US dollars)."
  type        = number
}

variable "alert_emails" {
  description = "Who hears when the month is forecast to pass 80% of the budget, and when it is spent, besides the subscription’s owners."
  type        = list(string)
  default     = []
}
