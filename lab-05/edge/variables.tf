variable "docker_host" {
  description = "Docker engine address; the pipeline sets it from the certificate step."
  type        = string
}

variable "port" {
  description = "The one host port this space was given."
  type        = number
}

variable "bind_ip" {
  description = "Host address the port is published on."
  type        = string
}

variable "public_url" {
  description = "Where the front door answers from outside."
  type        = string
}

variable "envs" {
  description = "Environments that get a route; each one is served by catshop-<env>-proxy."
  type        = list(string)
  default     = ["integration", "prod"]
}
