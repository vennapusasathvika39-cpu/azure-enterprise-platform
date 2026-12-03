variable "resource_group_name" {
  description = "UAT resource group"
  type        = string
  default     = "rg-order-uat"
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "Central India"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "uat"
}

variable "vnet_name" {
  description = "UAT virtual network"
  type        = string
  default     = "vnet-order-uat"
}

variable "address_space" {
  type    = list(string)
  default = ["10.30.0.0/16"]
}

variable "subnets" {
  description = "UAT subnet configuration"

  type = map(object({
    address_prefixes  = list(string)
    delegation        = optional(string)
    service_endpoints = optional(list(string), [])
  }))

  default = {
    snet-appgw = {
      address_prefixes = ["10.30.0.0/24"]
    }

    snet-web = {
      address_prefixes = ["10.30.1.0/24"]
    }

    snet-app = {
      address_prefixes = ["10.30.2.0/24"]
    }

    snet-db = {
      address_prefixes  = ["10.30.3.0/24"]
      delegation        = "Microsoft.DBforPostgreSQL/flexibleServers"
      service_endpoints = ["Microsoft.Storage"]
    }

    AzureBastionSubnet = {
      address_prefixes = ["10.30.4.0/26"]
    }

    snet-appsvc-integration = {
      address_prefixes = ["10.30.5.0/24"]
      delegation       = "Microsoft.Web/serverFarms"
    }

    snet-private-endpoints = {
      address_prefixes = ["10.30.6.0/24"]
    }
  }
}

variable "app_name" {
  description = "Globally unique UAT App Service name"
  type        = string
}

variable "app_service_sku" {
  type    = string
  default = "B1"
}

variable "postgres_admin_password" {
  type      = string
  sensitive = true
}

variable "ssh_public_key" {
  description = "SSH public key for UAT web VM"
  type        = string
  sensitive   = true
}

variable "ssl_certificate_password" {
  description = "Password for the Application Gateway certificate"
  type        = string
  sensitive   = true
}

variable "ssl_certificate_base64" {
  description = "Base64-encoded UAT Application Gateway PFX certificate"
  type        = string
  sensitive   = true
}
