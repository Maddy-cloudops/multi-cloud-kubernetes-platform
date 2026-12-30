module "platform" {
  source = "../../modules/aws-eks"

  name                = var.name
  admin_cidrs         = var.admin_cidrs
  node_count          = var.node_count
  node_instance_type  = var.node_instance_type
  kubernetes_version  = var.kubernetes_version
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
