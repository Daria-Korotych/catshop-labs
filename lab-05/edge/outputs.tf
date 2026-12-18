output "url" {
  value = var.public_url
}

output "network" {
  description = "Each environment's proxy joins this network."
  value       = docker_network.edge.name
}
