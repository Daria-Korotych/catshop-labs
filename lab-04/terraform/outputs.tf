output "url" {
  description = "Where the stack answers. Every probe reads it from here."
  value       = var.public_url
}

output "backends" {
  description = "The names in the proxy's list, to see count change it."
  value       = docker_container.web[*].name
}
