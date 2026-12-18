# All of these come from the pipeline as TF_VAR_*: the image from the resolve
# job, the rest from this GitHub Environment's secrets and variables.

variable "docker_host" {
  description = "Docker engine address; set from the certificate step."
  type        = string
}

variable "image" {
  description = "The app image by digest, resolved once and shared by both environments."
  type        = string
}

variable "db_password" {
  description = "From the environment secret DB_PASSWORD."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From the environment secret APP_SECRET."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From the environment variable CAT_GREETING."
  type        = string
}
