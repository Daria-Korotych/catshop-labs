output "backends" {
  value = docker_container.app[*].name
}

output "digest" {
  value = local.digest
}
