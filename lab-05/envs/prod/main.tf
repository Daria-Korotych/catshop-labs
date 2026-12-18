# The prod environment: the shared stack, with prod's own values.

terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

module "stack" {
  source = "../../modules/stack"

  env          = "prod"
  image        = var.image
  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting
  log_level    = "info"
}
