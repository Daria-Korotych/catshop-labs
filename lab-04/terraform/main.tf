# The place, declared: a database, web copies from one resource, and a proxy in
# front of them. Public images only; nothing is built or started by hand.

terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# Generated, never typed. It still ends up in the state as plain text.
resource "random_password" "db" {
  length  = 24
  special = false
}

# Containers find each other by name only on a network we create.
resource "docker_network" "stack" {
  name = "catshop-net"
}

resource "docker_volume" "db" {
  name = "catshop-db"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# No ports block: only containers on the network can reach the database.
resource "docker_container" "db" {
  name  = "catshop-db"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.stack.name
  }

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  # the data lives in the volume, so it survives a new container
  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U catshop -d catshop"]
    interval = "3s"
    timeout  = "3s"
    retries  = 20
  }
}

# One resource, var.replicas copies. The proxy's list follows this count.
resource "docker_container" "web" {
  count = var.replicas

  name     = "catshop-web-${count.index}"
  image    = docker_image.nginx.image_id
  hostname = "web-${count.index}" # what /whoami answers

  networks_advanced {
    name = docker_network.stack.name
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }
}

# The only container with a port, and only on the address the server gives us.
resource "docker_container" "proxy" {
  name  = "catshop-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.stack.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  # Using the web names here is what makes Terraform create the copies first.
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web[*].name
    })
  }
}
