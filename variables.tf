variable "project_id" {
  description = "Existing GCP project ID"
  type        = string
  default     = "project-03803aec-3f89-45cb-896"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "GCP project_id must be 6-30 characters, start with a lowercase letter, and contain only lowercase letters, numbers, or hyphens."
  }
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "asia-south1-a"
}

variable "frontend_machine_type" {
  description = "Frontend VM machine type"
  type        = string
  default     = "e2-small"
}

variable "backend_machine_type" {
  description = "Backend and MongoDB VM machine type"
  type        = string
  default     = "e2-medium"
}

variable "admin_cidr" {
  description = "Public IPv4 CIDR allowed to SSH to frontend, e.g. 203.0.113.10/32"
  type        = string
  default     = "0.0.0.0/0"
}

variable "ssh_username" {
  description = "Linux SSH username"
  type        = string
  default     = "rohit"
}
