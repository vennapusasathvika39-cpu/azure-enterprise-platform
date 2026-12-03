
data "azurerm_client_config" "current" {}
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}
module "key_vault" {
  source = "../../modules/key-vault"

  key_vault_name      = "kv-order-dev-2026xyz"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  environment         = var.environment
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

module "web" {
  source = "../../modules/web-iaas"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  subnet_id = module.network.subnet_ids["snet-web"]

  vm_name        = var.web_vm_name
  vm_size        = var.web_vm_size
  admin_username = var.admin_username
  ssh_public_key = var.ssh_public_key
  environment    = var.environment
}

module "app_paas" {
  source = "../../modules/app-paas"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  app_name          = var.app_name
  service_plan_name = "asp-order-dev"
  sku_name          = var.app_service_sku

  integration_subnet_id = module.network.subnet_ids[
    "snet-appsvc-integration"
  ]

  environment          = var.environment
  storage_account_name = "storderdev2026xyz"

  # Existing Dev PostgreSQL connection
  db_host = "order-postgres-dev-isc-2026.postgres.database.azure.com"
  db_port = "5432"
  db_name = "orderdb"
  db_user = "pgadminuser"

  # Password will be retrieved from Key Vault
  key_vault_secret_uri = "${module.key_vault.key_vault_uri}secrets/DB-PASSWORD/"
}
module "data_paas" {
  source = "../../modules/data-paas"

  create_postgres_server = false

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment

  vnet_id             = module.network.vnet_id
  delegated_subnet_id = module.network.subnet_ids["snet-db"]

  server_name = "order-postgres-dev-20261124"

  administrator_login    = "pgadminuser"
  administrator_password = var.postgres_admin_password

  database_name    = "orderdb"
  postgres_version = "16"

  sku_name              = "B_Standard_B1ms"
  storage_mb            = 32768
  backup_retention_days = 7

  # Blob Storage configuration
  storage_account_name = "storderdev2026xyz"

  storage_container_names = [
    "order-data",
    "telemetry-archive",
    "application-logs"
  ]

  private_endpoint_subnet_id = module.network.subnet_ids["snet-private-endpoints"]
}
data "azurerm_linux_web_app" "existing_dev" {
  name                = "order-api-dev-20261123xyz"
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_role_assignment" "dev_app_key_vault_secrets_user" {
  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = data.azurerm_linux_web_app.existing_dev.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}
# Allow Dev App Service to upload and read Blob Storage data
resource "azurerm_role_assignment" "dev_storage_blob_contributor" {
  scope                = module.data_paas.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.app_paas.app_service_principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_private_dns_zone" "dev_postgres_private_link" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dev_postgres_private_link" {
  name                  = "dev-postgres-private-link-vnet-link"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.dev_postgres_private_link.name
  virtual_network_id    = module.network.vnet_id
  registration_enabled  = false
}

resource "azurerm_private_endpoint" "dev_postgres" {
  name                = "pe-postgres-dev"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = module.network.subnet_ids["snet-private-endpoints"]

  private_service_connection {
    name                           = "psc-postgres-dev"
    private_connection_resource_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${azurerm_resource_group.main.name}/providers/Microsoft.DBforPostgreSQL/flexibleServers/order-postgres-dev-isc-2026"
    subresource_names              = ["postgresqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "postgres-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.dev_postgres_private_link.id]
  }

  depends_on = [
    module.data_paas,
    azurerm_private_dns_zone_virtual_network_link.dev_postgres_private_link
  ]
}

# Telemetry worker runs as a scheduled WebJob on the existing Linux App Service.
