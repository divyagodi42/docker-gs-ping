variable "name" {
  description = "Short project name used in resource names."
  type        = string
}

variable "environment" {
  description = "Environment name, for example dev or prod."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "image" {
  description = "Container image of the application. The application pipeline deploys new images."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "container_port" {
  description = "Port the application listens on."
  type        = number
  default     = 8080
}

variable "app_cpu" {
  description = "vCPU per replica."
  type        = number
}

variable "app_memory" {
  description = "Memory per replica, for example 1Gi."
  type        = string
}

variable "min_replicas" {
  description = "Replicas kept running (0 scales to zero when idle)."
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Most replicas under load."
  type        = number
  default     = 5
}

variable "registry_sku" {
  description = "Container Registry tier."
  type        = string
}

variable "monthly_budget" {
  description = "Monthly budget of the environment, in the subscription’s billing currency (the estimate is in US dollars); 0 for none."
  type        = number
}

variable "budget_alert_emails" {
  description = "Who hears when the month is forecast to pass 80% of the budget, and when it is spent."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
