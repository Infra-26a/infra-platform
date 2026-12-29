# Cluster name, for example "infra-dev-eks"
variable "name" {
  type = string
}

# Kubernetes version, for example "1.36"
variable "kubernetes_version" {
  type = string
}

# Subnets for the control plane network interfaces
variable "cluster_subnet_ids" {
  type = list(string)
}

# IAM roles that get full admin access inside the cluster
variable "admin_role_arns" {
  type = list(string)
}