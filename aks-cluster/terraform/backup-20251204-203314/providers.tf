provider "azurerm" {
  skip_provider_registration = true
  subscription_id            = "84d4786d-412e-4a8b-b362-bd3c3cb30fc3"

  features {}
}

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4"
    }
  }
}
