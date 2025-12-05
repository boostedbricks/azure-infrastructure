output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.cae_rg.name
}

output "container_app_environment_name" {
  description = "Name of the Container Apps Environment"
  value       = azurerm_container_app_environment.arcade_env.name
}

output "super_mario_url" {
  description = "URL for Super Mario"
  value       = "https://${azurerm_container_app.super_mario.ingress[0].fqdn}"
}

output "tetris_url" {
  description = "URL for Tetris"
  value       = "https://${azurerm_container_app.tetris.ingress[0].fqdn}"
}

output "nginx_hello_url" {
  description = "URL for NGINX Hello Demo"
  value       = "https://${azurerm_container_app.nginx_hello.ingress[0].fqdn}"
}

output "whoami_url" {
  description = "URL for WhoAmI"
  value       = "https://${azurerm_container_app.whoami.ingress[0].fqdn}"
}

output "hello_world_url" {
  description = "URL for Hello World"
  value       = "https://${azurerm_container_app.hello_world.ingress[0].fqdn}"
}

output "httpd_url" {
  description = "URL for Apache HTTPD"
  value       = "https://${azurerm_container_app.httpd.ingress[0].fqdn}"
}

output "all_app_urls" {
  description = "All application URLs"
  value = {
    "Super Mario"   = "https://${azurerm_container_app.super_mario.ingress[0].fqdn}"
    "Tetris"        = "https://${azurerm_container_app.tetris.ingress[0].fqdn}"
    "NGINX Hello"   = "https://${azurerm_container_app.nginx_hello.ingress[0].fqdn}"
    "WhoAmI"        = "https://${azurerm_container_app.whoami.ingress[0].fqdn}"
    "Hello World"   = "https://${azurerm_container_app.hello_world.ingress[0].fqdn}"
    "Apache HTTPD"  = "https://${azurerm_container_app.httpd.ingress[0].fqdn}"
  }
}
