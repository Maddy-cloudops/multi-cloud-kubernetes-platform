variable "name" {
  type        = string
  description = "Lowercase resource name prefix (3-20 characters)"
  default     = "platform-aws"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,18}[a-z0-9]$", var.name))
    error_message = "Use a lowercase 3-20 character name, starting with a letter and ending with a letter or digit."
  }
}
variable "admin_cidrs" {
  type        = list(string)
  description = "Approved IPv4 CIDRs (/24 through /32) for Kubernetes API access; never 0.0.0.0/0."
  validation {
    condition = length(var.admin_cidrs) > 0 && alltrue([
      for cidr in var.admin_cidrs : can(cidrnetmask(cidr)) && can(regex("/(2[4-9]|3[0-2])$", cidr)) && !contains(["203.0.113.10/32", "0.0.0.0/32"], cidr)
    ])
    error_message = "Replace the sample with at least one real approved IPv4 admin CIDR (/24 through /32)."
  }
}
variable "node_count" {
  type        = number
  description = "Lab worker count; bounded to control cost."
  default     = 2
  validation {
    condition     = var.node_count >= 1 && var.node_count <= 3 && floor(var.node_count) == var.node_count
    error_message = "Use an integer between 1 and 3."
  }
}

variable "region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}
variable "node_instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.medium"
}
variable "kubernetes_version" {
  type        = string
  description = "Optional Kubernetes minor version; null selects the provider default"
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Resource ownership and environment labels"
  default     = { environment = "lab", managed-by = "terraform" }
}
