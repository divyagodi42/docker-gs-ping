variable "name" {
  description = "The name of the container app."
  type        = string
}

variable "container_name" {
  description = "The name of its container."
  type        = string
}

variable "environment_id" {
  description = "The Container Apps environment it runs in."
  type        = string
}

variable "resource_group_name" {
  description = "The resource group it belongs to."
  type        = string
}

variable "workload_profile_name" {
  description = "The workload profile it runs on, in an environment that has profiles."
  type        = string
  default     = null
}

variable "registry_server" {
  description = "The registry its images come from."
  type        = string
}

variable "identity_id" {
  description = "The identity the application runs as."
  type        = string
}

variable "identity_client_id" {
  description = "Its client ID, for the application’s Azure SDKs."
  type        = string
}

variable "application_insights_connection_string" {
  description = "Where the application sends its traces."
  type        = string
  sensitive   = true
}

variable "settings" {
  description = "Settings the application reads."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets the application reads: environment variable to Key Vault secret ID."
  type        = map(string)
  default     = {}
}

variable "image" {
  description = "The image to start with. The application pipeline deploys new ones."
  type        = string
}

variable "container_port" {
  description = "The port the application listens on."
  type        = number
}

variable "cpu" {
  description = "vCPU per replica."
  type        = number
}

variable "memory" {
  description = "Memory per replica, for example 1Gi."
  type        = string
}

variable "min_replicas" {
  description = "Replicas kept running (0 scales to zero when idle)."
  type        = number
}

variable "max_replicas" {
  description = "Most replicas under load."
  type        = number
}

variable "health_path" {
  description = "The path its health check asks; null for none."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags it carries."
  type        = map(string)
  default     = {}
}
