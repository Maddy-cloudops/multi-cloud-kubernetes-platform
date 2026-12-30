module "platform" {
  source = "../../modules/azure-aks"

  name                = var.name
  admin_cidrs         = var.admin_cidrs
  node_count          = var.node_count
  location            = var.location
  node_vm_size        = var.node_vm_size
  kubernetes_version  = var.kubernetes_version
  tags                = var.tags
}

output "cluster_name" {
  value = module.platform.cluster_name
}

output "endpoint" {
  value = module.platform.endpoint
}

output "network_id" {
  value = module.platform.network_id
}

output "resource_group_name" {
  value = module.platform.resource_group_name
}
