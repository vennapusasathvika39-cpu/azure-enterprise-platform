
variable "key_vault_name" {
  description = "Globally unique Azure Key Vault name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for Key Vault"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}
