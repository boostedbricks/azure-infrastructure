# Outputs for Container Apps Environment

output "resource_group_name" {
  value = azurerm_resource_group.cae_rg.name
}

output "environment_name" {
  value = azurerm_container_app_environment.arcade_env.name
}

output "acr_login_server" {
  value = data.azurerm_container_registry.shared.login_server
}

# 🎮 Game URLs
output "games" {
  value = {
    "🐍 Snake"       = "https://${azurerm_container_app.snake.ingress[0].fqdn}"
    "🍄 Super Mario" = "https://${azurerm_container_app.super_mario.ingress[0].fqdn}"
    "🧱 Tetris"      = "https://${azurerm_container_app.tetris.ingress[0].fqdn}"
  }
}

# 🔧 Test Apps  
output "test_apps" {
  value = {
    "🌐 NGINX"       = "https://${azurerm_container_app.nginx_hello.ingress[0].fqdn}"
    "🤷 WhoAmI"      = "https://${azurerm_container_app.whoami.ingress[0].fqdn}"
    "👋 Hello World" = "https://${azurerm_container_app.hello_world.ingress[0].fqdn}"
  }
}
