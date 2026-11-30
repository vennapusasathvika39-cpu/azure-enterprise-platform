
variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  description = "Existing Application Gateway subnet ID"
  type        = string
}

variable "backend_fqdn" {
  description = "UAT App Service hostname"
  type        = string
}

variable "environment" {
  type = string
}
