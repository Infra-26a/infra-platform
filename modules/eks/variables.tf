# Cluster name, for example "dev-eks-us-east-1"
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
# Size of each worker node server, for example "t3.medium"
variable "instance_type" {
  type = string
}
# Subnets where the worker nodes run
variable "node_subnet_ids" {
  type = list(string)
}

# Fewest worker nodes
variable "min_size" {
  type = number
}

# Worker nodes to start with
variable "desired_size" {
  type = number
}

# Most worker nodes
variable "max_size" {
  type = number
}
