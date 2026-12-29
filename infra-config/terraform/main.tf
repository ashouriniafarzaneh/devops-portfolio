terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

variable "location" {
  type = string
}

variable "tags" {
  type = map(string)
}

resource "azurerm_resource_group" "devops" {
  name     = "rg-devops-lab"
  location = var.location
  tags     = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

data "azurerm_resources" "lab" {
  resource_group_name = azurerm_resource_group.devops.name
}

output "infrastructure_inventory" {
  value = [
    for r in data.azurerm_resources.lab.resources : {
      name     = r.name
      type     = r.type
      location = r.location
    }
  ]
}
