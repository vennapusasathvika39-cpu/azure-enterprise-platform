variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment" {
  type = string
}

variable "vnet_id" {
  type = string
}

variable "delegated_subnet_id" {
  type = string
}

variable "server_name" {
  type = string
}

variable "administrator_login" {
  type    = string
  default = "pgadminuser"
}

variable "administrator_password" {
  type      = string
  sensitive = true
}

variable "database_name" {
  type    = string
  default = "orderdb"
}

variable "postgres_version" {
  type    = string
  default = "16"
}

variable "sku_name" {
  type    = string
  default = "B_Standard_B1ms"
}

variable "storage_mb" {
  type    = number
  default = 32768
}

variable "backup_retention_days" {
  type    = number
  default = 7
}
variable "create_postgres_server" {
  description = "Whether to create a PostgreSQL server"
  type        = bool
  default     = false
}
variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string
}

variable "storage_container_names" {
  description = "Blob containers for application data and logs"
  type        = list(string)
  default     = ["order-data", "telemetry-archive", "application-logs"]
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for Storage private endpoint"
  type        = string
}
variable "zone" {
  description = "Availability zone for PostgreSQL"
  type        = string
  default     = null
}