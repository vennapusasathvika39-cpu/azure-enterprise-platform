

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "app_name" {
  type = string
}

variable "service_plan_name" {
  type = string
}

variable "sku_name" {
  type    = string
  default = "B1"
}

variable "integration_subnet_id" {
  type = string
}

variable "environment" {
  type = string
}

variable "db_host" {
  type    = string
  default = null
}

variable "db_port" {
  type    = string
  default = "5432"
}

variable "db_name" {
  type    = string
  default = null
}

variable "db_user" {
  type    = string
  default = null
}


variable "key_vault_secret_uri" {
  description = "URI of the PostgreSQL password secret in Key Vault"
  type        = string
  default     = null
}
variable "storage_account_name" {
  description = "Storage Account name for this environment"
  type        = string
}
