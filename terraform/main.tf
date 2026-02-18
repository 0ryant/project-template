terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 3.0" }
    cloudflare = { source = "cloudflare/cloudflare", version = "~> 4.0" }
  }
}

provider "azurerm" { features {} skip_provider_registration = true }
provider "cloudflare" {}

locals { app_name = "{{PROJECT_NAME}}" }

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.app_name}-prod"
  location = "westeurope"
}

resource "azurerm_container_app_environment" "main" {
  name                       = "cae-${local.app_name}-prod"
  location                   = azurerm_resource_group.main.location
  resource_group_name        = azurerm_resource_group.main.name
}

resource "azurerm_container_app" "main" {
  name                         = "ca-${local.app_name}-prod"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name
  
  ingress {
    external_enabled = true
    target_port      = 8080
  }
  
  template {
    container {
      name  = local.app_name
      image = "ghcr.io/{{GITHUB_USERNAME}}/{{PROJECT_NAME}}:latest"
    }
  }
}

data "cloudflare_zone" "main" { name = "{{DNS_ZONE}}" }

resource "cloudflare_record" "app" {
  zone_id = data.cloudflare_zone.main.id
  name    = "{{DNS_SUBDOMAIN}}"
  type    = "CNAME"
  value   = azurerm_container_app.main.latest_revision_fqdn
  proxied = true
}