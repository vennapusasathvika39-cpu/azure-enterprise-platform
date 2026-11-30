
variable "resource_group_name" {
  description = "Resource group for the network"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "address_space" {
  description = "Virtual network address space"
  type        = list(string)
}


variable "subnets" {
  description = "Subnet configurations"

  type = map(object({
    address_prefixes  = list(string)
    delegation        = optional(string)
    service_endpoints = optional(list(string), [])
  }))
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}