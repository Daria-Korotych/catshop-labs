# docker_host, port, bind_ip and public_url come from the course workflow, so
# none of them has a default that would only work on one machine.

variable "docker_host" {
  type        = string
  description = "Where the Docker daemon listens. The workflow sets TF_VAR_docker_host."
}

variable "port" {
  type        = number
  description = "The host port the proxy publishes on."
}

variable "bind_ip" {
  type        = string
  description = "The host address the proxy port is bound to."
}

variable "public_url" {
  type        = string
  description = "Where the stack answers from the outside."
}

variable "replicas" {
  type        = number
  description = "How many web copies sit behind the proxy."
  default     = 2

  validation {
    condition     = var.replicas >= 2
    error_message = "One copy is nothing to balance."
  }
}
