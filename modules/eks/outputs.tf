# Cluster name, used by kubectl and by other teams
output "cluster_name" {
  value = aws_eks_cluster.this.name
}

# Address of the Kubernetes API
output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}

# Kubernetes version the control plane runs
output "cluster_version" {
  value = aws_eks_cluster.this.version
}