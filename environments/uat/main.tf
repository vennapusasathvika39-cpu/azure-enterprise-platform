
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}

module "network" {
  source = "../../modules/network"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  vnet_name     = var.vnet_name
  address_space = var.address_space
  subnets       = var.subnets
  environment   = var.environment
}

module "app_paas" {
  storage_account_name = "storderuat2026xyz"
  key_vault_secret_uri = "https://kv-order-uat-2026xyz.vault.azure.net/secrets/DB-PASSWORD/"
  source               = "../../modules/app-paas"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  app_name          = var.app_name
  service_plan_name = "asp-order-uat"
  sku_name          = var.app_service_sku

  integration_subnet_id = module.network.subnet_ids[
    "snet-appsvc-integration"
  ]

  environment = var.environment

  db_host = module.data_paas.postgres_fqdn
  db_port = "5432"
  db_name = "orderdb_uat"
  db_user = "pgadminuser"

}

module "data_paas" {
  zone   = "2"
  source = "../../modules/data-paas"

  create_postgres_server = true

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment

  vnet_id             = module.network.vnet_id
  delegated_subnet_id = module.network.subnet_ids["snet-db"]

  server_name            = "order-postgres-uat-20261127"
  administrator_login    = "pgadminuser"
  administrator_password = var.postgres_admin_password

  database_name    = "orderdb_uat"
  postgres_version = "16"

  sku_name              = "GP_Standard_D2s_v3"
  storage_mb            = 32768
  backup_retention_days = 7

  # Blob Storage configuration
  storage_account_name = "storderuat2026xyz"

  storage_container_names = [
    "order-data",
    "telemetry-archive",
    "application-logs"
  ]

  private_endpoint_subnet_id = module.network.subnet_ids["snet-private-endpoints"]
}

data "azurerm_client_config" "current" {}

module "key_vault" {
  source = "../../modules/key-vault"

  key_vault_name      = "kv-order-uat-2026xyz"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  environment         = var.environment
}
module "web_iaas" {
  source = "../../modules/web-iaas"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  subnet_id = module.network.subnet_ids["snet-web"]

  vm_name = "vm-order-web-uat"
  vm_size = "Standard_B2s_v2"

  admin_username = "azureuser"

  ssh_public_key = var.ssh_public_key

  environment = var.environment
}

module "app_gateway" {
  source = "../../modules/app-gateway"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  environment = var.environment

  # Application Gateway subnet
  subnet_id = module.network.subnet_ids["snet-appgw"]

  # Backend servers
  backend_private_ip = module.web_iaas.web_vm_private_ip
  backend_fqdn       = module.app_paas.default_hostname

  # HTTPS certificate supplied securely through the GitHub environment secret
  ssl_certificate_password = var.ssl_certificate_password
  ssl_certificate_base64   = var.ssl_certificate_base64
}

resource "azurerm_role_assignment" "uat_app_key_vault_secrets_user" {
  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.app_paas.app_service_principal_id
  principal_type       = "ServicePrincipal"
}

# Allow the UAT App Service managed identity to upload and read private Blob data.
resource "azurerm_role_assignment" "uat_storage_blob_contributor" {
  scope                = module.data_paas.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.app_paas.app_service_principal_id
  principal_type       = "ServicePrincipal"
}

# Telemetry worker runs as a scheduled WebJob on the existing Linux App Service.
