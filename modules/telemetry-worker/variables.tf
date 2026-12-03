variable "resource_group_name" {
  type = string
}
variable "location" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "vm_name" {
  type = string
}
variable "vm_size" {
  type    = string
  default = "Standard_B2als_v2"
}
variable "admin_username" {
  type = string
}
variable "ssh_public_key" {
  type      = string
  sensitive = true
}
variable "environment" {
  type = string
}
variable "key_vault_url" {
  type = string
}
variable "db_host" {
  type = string
}
variable "db_name" {
  type = string
}
variable "db_user" {
  type = string
}
variable "storage_account_name" {
  type = string
}