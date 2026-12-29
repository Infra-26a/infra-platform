# ---------- Control plane (run by AWS) ----------

# Role that EKS uses to manage the cluster
resource "aws_iam_role" "cluster" {
  name = "${var.name}-cluster"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

# Permissions the control plane needs, maintained by AWS
resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# The EKS cluster
resource "aws_eks_cluster" "this" {
  name     = var.name
  version  = var.kubernetes_version
  role_arn = aws_iam_role.cluster.arn

  vpc_config {
    subnet_ids              = var.cluster_subnet_ids
    endpoint_public_access  = true  # kubectl works from our laptops, with AWS sign-in
    endpoint_private_access = false # AWS default
  }

  # Access is managed with access entries (below). This cannot be switched back
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true # AWS default: the pipeline role is admin
  }

  # AWS upgrades the cluster when its version leaves standard support,
  # instead of charging more for extended support
  upgrade_policy {
    support_type = "STANDARD"
  }

  # The role needs its permissions before the cluster is created
  depends_on = [aws_iam_role_policy_attachment.cluster]
}

# ---------- Access for our team ----------

# Lets each admin role sign in to the cluster
resource "aws_eks_access_entry" "admin" {
  for_each = toset(var.admin_role_arns)

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value
}

# Gives each admin role full admin rights in the whole cluster
resource "aws_eks_access_policy_association" "admin" {
  for_each = aws_eks_access_entry.admin

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}