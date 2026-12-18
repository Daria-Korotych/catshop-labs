# One environment: its own network and database, N copies of the app from one
# resource, and a proxy that is the only member of the shared edge network.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

locals {
  prefix = "catshop-${var.env}"
  digest = regex("sha256:[0-9a-f]{64}$", var.image)
}

# Only this environment's containers are on it, so the other environment
# cannot even resolve this database's name.
resource "docker_network" "env" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "db" {
  name = "${local.prefix}-db"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# Kept on destroy: both environments run the same image, and each state has
# its own docker_image for it.
resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "${local.prefix}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.env.name
  }

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U catshop -d catshop"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }
}

resource "docker_container" "app" {
  count   = var.replicas
  name    = "${local.prefix}-app-${count.index}"
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.env.name
  }

  env = [
    "APP_ENV=${var.env}",
    "INSTANCE_ID=${var.env}-app-${count.index}",
    "IMAGE_DIGEST=${local.digest}",
    "DATABASE_URL=postgresql://catshop:${urlencode(var.db_password)}@${docker_container.db.name}:5432/catshop",
    "APP_SECRET=${var.app_secret}",
    "CAT_GREETING=${var.cat_greeting}",
    "LOG_LEVEL=${var.log_level}",
  ]
}

resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.env.name
  }

  # The edge reaches this environment only through the proxy.
  networks_advanced {
    name = var.edge_network
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", { backends = docker_container.app[*].name })
  }
}
