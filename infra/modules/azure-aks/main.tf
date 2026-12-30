resource "azurerm_resource_group" "platform" {
  name     = "${var.name}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "platform" {
  name                = "${var.name}-vnet"
  address_space       = ["10.20.0.0/16"]
  resource_group_name = azurerm_resource_group.platform.name
  location            = azurerm_resource_group.platform.location
  tags                = var.tags
}

resource "azurerm_subnet" "nodes" {
  name                 = "nodes"
  resource_group_name  = azurerm_resource_group.platform.name
  virtual_network_name = azurerm_virtual_network.platform.name
  address_prefixes     = ["10.20.1.0/24"]
}

# Precreate the identity so subnet permissions exist before AKS provisioning.
resource "azurerm_user_assigned_identity" "cluster" {
  name                = "${var.name}-identity"
  resource_group_name = azurerm_resource_group.platform.name
  location            = azurerm_resource_group.platform.location
  tags                = var.tags
}

resource "azurerm_role_assignment" "network" {
  scope                = azurerm_subnet.nodes.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.cluster.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_kubernetes_cluster" "platform" {
  name                           = var.name
  location                       = azurerm_resource_group.platform.location
  resource_group_name            = azurerm_resource_group.platform.name
  dns_prefix                     = var.name
  kubernetes_version             = var.kubernetes_version
  sku_tier                       = "Free"
  role_based_access_control_enabled = true
  private_cluster_enabled        = false
  oidc_issuer_enabled             = true
  workload_identity_enabled      = true
  tags                           = var.tags

  api_server_access_profile {
    authorized_ip_ranges = var.admin_cidrs
  }

  default_node_pool {
    name                 = "system"
    vm_size              = var.node_vm_size
    node_count           = var.node_count
    vnet_subnet_id       = azurerm_subnet.nodes.id
    node_public_ip_enabled = false
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cluster.id]
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    pod_cidr            = "10.244.0.0/16"
    service_cidr        = "10.2.0.0/16"
    dns_service_ip      = "10.2.0.10"
    load_balancer_sku   = "standard"
    outbound_type       = "loadBalancer"
  }

  depends_on = [azurerm_role_assignment.network]
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.platform.name
}
output "endpoint" {
  value = azurerm_kubernetes_cluster.platform.fqdn
}
output "network_id" {
  value = azurerm_virtual_network.platform.id
}
output "resource_group_name" {
  value = azurerm_resource_group.platform.name
}
