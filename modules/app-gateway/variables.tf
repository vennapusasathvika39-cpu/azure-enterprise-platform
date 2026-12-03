variable "backend_fqdn" {
  description = "App Service backend hostname"
  type        = string
}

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

variable "backend_private_ip" {
  description = "Private IP address of the Nginx web VM"
  type        = string
}

variable "environment" {
  type = string
}

variable "ssl_certificate_password" {
  description = "Password for the UAT Application Gateway PFX certificate"
  type        = string
  sensitive   = true
}

variable "ssl_certificate_base64" {
  description = "Base64-encoded PFX certificate for Application Gateway"
  type        = string
  sensitive   = true
}
