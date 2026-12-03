

variable "resource_group_name" {
  description = "Name of the development resource group"
  type        = string
  default     = "rg-order-dev"
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "Central India"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vnet_name" {
  description = "Development VNet name"
  type        = string
  default     = "vnet-order-dev"
}

variable "address_space" {
  description = "Development VNet address space"
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "subnets" {
  description = "Development subnet configuration"

  type = map(object({
    address_prefixes  = list(string)
    delegation        = optional(string)
    service_endpoints = optional(list(string), [])
  }))

  default = {
    snet-appgw = {
      address_prefixes = ["10.20.0.0/24"]
    }

    snet-web = {
      address_prefixes = ["10.20.1.0/24"]
    }

    snet-app = {
      address_prefixes = ["10.20.2.0/24"]
    }

    snet-db = {
      address_prefixes = ["10.20.3.0/24"]
      delegation       = "Microsoft.DBforPostgreSQL/flexibleServers"
    }

    AzureBastionSubnet = {
      address_prefixes = ["10.20.4.0/26"]
    }

    snet-appsvc-integration = {
      address_prefixes = ["10.20.5.0/24"]
      delegation       = "Microsoft.Web/serverFarms"
    }

    snet-private-endpoints = {
      address_prefixes = ["10.20.6.0/24"]
    }
  }
}

variable "web_vm_name" {
  type    = string
  default = "vm-order-web-dev"
}

variable "web_vm_size" {
  type    = string
  default = "Standard_B2s_v2"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "app_name" {
  description = "Globally unique Azure App Service name"
  type        = string
}

variable "app_service_sku" {
  description = "Azure App Service Plan pricing tier"
  type        = string
  default     = "B1"
}

variable "postgres_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}

# Shared workflow variable; unused by the Dev Application Gateway.
variable "ssl_certificate_password" {
  description = "Unused in Dev; present for a consistent CI variable set"
  type        = string
  sensitive   = true
  default     = ""
}
