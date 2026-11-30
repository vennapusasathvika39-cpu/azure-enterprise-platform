
resource "azurerm_public_ip" "this" {
  name                = "pip-agw-order-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_application_gateway" "this" {
  name                = "agw-order-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  firewall_policy_id  = azurerm_web_application_firewall_policy.this.id

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 2
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = var.subnet_id
  }

  frontend_ip_configuration {
    name                 = "frontend-public-ip"
    public_ip_address_id = azurerm_public_ip.this.id
  }

  frontend_port {
    name = "frontend-http-port"
    port = 80
  }

  backend_address_pool {
    name  = "uat-app-backend"
    fqdns = [var.backend_fqdn]
  }

  probe {
    name                                      = "uat-app-health-probe"
    protocol                                  = "Https"
    path                                      = "/"
    interval                                  = 30
    timeout                                   = 30
    unhealthy_threshold                       = 3
    host                                      = var.backend_fqdn
    pick_host_name_from_backend_http_settings = false

    match {
      status_code = ["200-399"]
    }
  }

  backend_http_settings {
    name                  = "backend-https-settings"
    cookie_based_affinity = "Disabled"
    port                  = 443
    protocol              = "Https"
    request_timeout       = 30
    host_name             = var.backend_fqdn
    probe_name            = "uat-app-health-probe"
  }

  http_listener {
    name                           = "uat-http-listener"
    frontend_ip_configuration_name = "frontend-public-ip"
    frontend_port_name             = "frontend-http-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "uat-routing-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "uat-http-listener"
    backend_address_pool_name  = "uat-app-backend"
    backend_http_settings_name = "backend-https-settings"
  }

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}
