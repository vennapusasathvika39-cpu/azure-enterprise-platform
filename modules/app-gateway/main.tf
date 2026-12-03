
# -------------------------------------------------
# Web Application Firewall Policy
# -------------------------------------------------


# -------------------------------------------------
# Public IP
# -------------------------------------------------

resource "azurerm_public_ip" "this" {
  name                = "pip-agw-order-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}

# -------------------------------------------------
# Application Gateway
# -------------------------------------------------

resource "azurerm_application_gateway" "this" {
  name                = "agw-order-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  firewall_policy_id = azurerm_web_application_firewall_policy.this.id

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 2
  }

  # Gateway subnet
  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = var.subnet_id
  }

  # Frontend public IP
  frontend_ip_configuration {
    name                 = "frontend-public-ip"
    public_ip_address_id = azurerm_public_ip.this.id
  }

  # Frontend ports
  frontend_port {
    name = "frontend-http-port"
    port = 80
  }

  frontend_port {
    name = "frontend-https-port"
    port = 443
  }

  # HTTPS certificate
  ssl_certificate {
    name = "uat-selfsigned-cert"

    # AzureRM expects the PFX payload as a Base64-encoded string.
    data = var.ssl_certificate_base64

    password = var.ssl_certificate_password
  }

  # -------------------------------------------------
  # Backend address pools
  # -------------------------------------------------

  # Private Nginx VM
  backend_address_pool {
    name         = "uat-nginx-backend"
    ip_addresses = [var.backend_private_ip]
  }

  # Azure App Service API
  backend_address_pool {
    name  = "uat-app-backend"
    fqdns = [var.backend_fqdn]
  }

  # -------------------------------------------------
  # Health probes
  # -------------------------------------------------

  probe {
    name                = "uat-nginx-health-probe"
    protocol            = "Http"
    host                = var.backend_private_ip
    path                = "/"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3

    match {
      status_code = ["200-399"]
    }
  }

  probe {
    name                = "uat-app-health-probe"
    protocol            = "Https"
    host                = var.backend_fqdn
    path                = "/api/health"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3

    match {
      status_code = ["200-399"]
    }
  }

  # -------------------------------------------------
  # Backend HTTP settings
  # -------------------------------------------------

  backend_http_settings {
    name                  = "uat-nginx-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
    probe_name            = "uat-nginx-health-probe"
  }

  backend_http_settings {
    name                  = "backend-https-settings"
    cookie_based_affinity = "Disabled"
    port                  = 443
    protocol              = "Https"
    host_name             = var.backend_fqdn
    request_timeout       = 30
    probe_name            = "uat-app-health-probe"
  }

  # -------------------------------------------------
  # HTTP listener
  # -------------------------------------------------

  http_listener {
    name                           = "uat-http-listener"
    frontend_ip_configuration_name = "frontend-public-ip"
    frontend_port_name             = "frontend-http-port"
    protocol                       = "Http"
  }

  # -------------------------------------------------
  # HTTPS listener
  # -------------------------------------------------

  http_listener {
    name                           = "uat-https-listener"
    frontend_ip_configuration_name = "frontend-public-ip"
    frontend_port_name             = "frontend-https-port"
    protocol                       = "Https"
    ssl_certificate_name           = "uat-selfsigned-cert"
  }

  # -------------------------------------------------
  # HTTP to HTTPS redirect
  # -------------------------------------------------

  redirect_configuration {
    name                 = "uat-http-to-https"
    redirect_type        = "Permanent"
    target_listener_name = "uat-https-listener"
    include_path         = true
    include_query_string = true
  }

  # -------------------------------------------------
  # URL path-based routing
  # -------------------------------------------------

  url_path_map {
    name = "uat-api-path-map"

    default_backend_address_pool_name = "uat-nginx-backend"

    default_backend_http_settings_name = "uat-nginx-http-settings"

    path_rule {
      name = "uat-api-paths"

      paths = [
        "/api",
        "/api/*"
      ]

      backend_address_pool_name  = "uat-app-backend"
      backend_http_settings_name = "backend-https-settings"
    }
  }

  # -------------------------------------------------
  # HTTP routing rule
  # -------------------------------------------------

  request_routing_rule {
    name                        = "uat-http-redirect-rule"
    priority                    = 100
    rule_type                   = "Basic"
    http_listener_name          = "uat-http-listener"
    redirect_configuration_name = "uat-http-to-https"
  }

  # -------------------------------------------------
  # HTTPS path-based routing rule
  # -------------------------------------------------

  request_routing_rule {
    name               = "uat-https-path-rule"
    priority           = 200
    rule_type          = "PathBasedRouting"
    http_listener_name = "uat-https-listener"
    url_path_map_name  = "uat-api-path-map"
  }

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}
