variable "env" {
  description = "Environment name; prefixes every container, network and volume."
  type        = string
}

variable "image" {
  description = "The app image, pinned by digest."
  type        = string

  validation {
    condition     = can(regex("^[^@]+@sha256:[0-9a-f]{64}$", var.image))
    error_message = "image must be pinned by digest (name@sha256:...). A tag can move."
  }
}

variable "replicas" {
  description = "How many copies of the app run behind the proxy."
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 2
    error_message = "At least two copies, so one can fail."
  }
}

variable "db_password" {
  description = "Postgres password; also goes into the app's DATABASE_URL, so letters and digits only."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "The app's own secret."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "Not secret, different per environment."
  type        = string
}

variable "log_level" {
  description = "App log level."
  type        = string
}

variable "edge_network" {
  description = "The network the front door lives on (edge root)."
  type        = string
  default     = "catshop-edge"
}
