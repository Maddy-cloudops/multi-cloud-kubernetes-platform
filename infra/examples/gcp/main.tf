module "platform" {
  source = "../../modules/gcp-gke"

  name                = var.name
  admin_cidrs         = var.admin_cidrs
  node_count          = var.node_count
  project_id          = var.project_id
  region              = var.region
  zone                = var.zone
  node_machine_type   = var.node_machine_type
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
