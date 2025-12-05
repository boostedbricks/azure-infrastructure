# Resource Group
resource "azurerm_resource_group" "cae_rg" {
  name     = var.resource_group_name
  location = var.location
}

# Log Analytics Workspace (required for Container Apps Environment)
resource "azurerm_log_analytics_workspace" "logs" {
  name                = var.log_analytics_workspace_name
  location            = azurerm_resource_group.cae_rg.location
  resource_group_name = azurerm_resource_group.cae_rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Container Apps Environment
resource "azurerm_container_app_environment" "arcade_env" {
  name                       = var.environment_name
  location                   = azurerm_resource_group.cae_rg.location
  resource_group_name        = azurerm_resource_group.cae_rg.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id
}

# App 1: Super Mario (Known to work)
resource "azurerm_container_app" "super_mario" {
  name                         = "super-mario"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "super-mario"
      image  = "sevenajay/mario:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

# App 2: Tetris (Known to work)
resource "azurerm_container_app" "tetris" {
  name                         = "tetris"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "tetris"
      image  = "bsord/tetris:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

# App 3: NGINX Hello Demo
resource "azurerm_container_app" "nginx_hello" {
  name                         = "nginx-hello"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "nginx-hello"
      image  = "nginxdemos/hello:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

# App 4: WhoAmI (Shows request info)
resource "azurerm_container_app" "whoami" {
  name                         = "whoami"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "whoami"
      image  = "traefik/whoami:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

# App 5: Hello World (Multi-language demo)
resource "azurerm_container_app" "hello_world" {
  name                         = "hello-world"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "hello-world"
      image  = "crccheck/hello-world:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 8000
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

# App 6: Apache HTTPD
resource "azurerm_container_app" "httpd" {
  name                         = "httpd"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "httpd"
      image  = "httpd:alpine"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 0
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
