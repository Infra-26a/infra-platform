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

# ---------- Worker nodes (self-managed) ----------

# Role that the worker nodes use
resource "aws_iam_role" "node" {
  name = "${var.name}-node"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# Permissions nodes need: join the cluster, manage pod networking, pull images
resource "aws_iam_role_policy_attachment" "node" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly",
  ])

  role       = aws_iam_role.node.name
  policy_arn = each.value
}

# Puts the node role on the EC2 servers
resource "aws_iam_instance_profile" "node" {
  name = "${var.name}-node"
  role = aws_iam_role.node.name
}

# Lets servers with the node role join the cluster as nodes
resource "aws_eks_access_entry" "node" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_iam_role.node.arn
  type          = "EC2_LINUX"
}
# The newest Amazon Linux 2023 image that AWS publishes for our Kubernetes version
data "aws_ssm_parameter" "node_ami" {
  name = "/aws/service/eks/optimized-ami/${var.kubernetes_version}/amazon-linux-2023/x86_64/standard/recommended/image_id"
}

# Blueprint for each worker node server
resource "aws_launch_template" "node" {
  name_prefix   = "${var.name}-node-"
  image_id      = data.aws_ssm_parameter.node_ami.insecure_value
  instance_type = var.instance_type

  iam_instance_profile {
    arn = aws_iam_instance_profile.node.arn
  }

  network_interfaces {
    associate_public_ip_address = true # no NAT, so nodes need a public IP to reach AWS
    # Security group made by EKS: lets nodes and the control plane talk to each other
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  # Tells the server which cluster to join when it starts
  user_data = base64encode(<<-EOT
    MIME-Version: 1.0
    Content-Type: multipart/mixed; boundary="BOUNDARY"

    --BOUNDARY
    Content-Type: application/node.eks.aws

    ---
    apiVersion: node.eks.aws/v1alpha1
    kind: NodeConfig
    spec:
      cluster:
        name: ${aws_eks_cluster.this.name}
        apiServerEndpoint: ${aws_eks_cluster.this.endpoint}
        certificateAuthority: ${aws_eks_cluster.this.certificate_authority[0].data}
        cidr: ${aws_eks_cluster.this.kubernetes_network_config[0].service_ipv4_cidr}

    --BOUNDARY--
  EOT
  )
}
# The one node group: keeps the number of servers between min and max
resource "aws_autoscaling_group" "node" {
  name                = "${var.name}-nodes"
  vpc_zone_identifier = var.node_subnet_ids
  min_size            = var.min_size
  desired_capacity    = var.desired_size
  max_size            = var.max_size

  launch_template {
    id      = aws_launch_template.node.id
    version = aws_launch_template.node.latest_version
  }

  tag {
    key                 = "Name"
    value               = "${var.name}-node"
    propagate_at_launch = true
  }

  # Marks the servers as part of our cluster
  tag {
    key                 = "kubernetes.io/cluster/${var.name}"
    value               = "owned"
    propagate_at_launch = true
  }

  # These two tags let Cluster Autoscaler find this group once it is installed
  tag {
    key                 = "k8s.io/cluster-autoscaler/enabled"
    value               = "true"
    propagate_at_launch = false
  }

  tag {
    key                 = "k8s.io/cluster-autoscaler/${var.name}"
    value               = "owned"
    propagate_at_launch = false
  }

  # Cluster Autoscaler will change the number of servers, so Terraform must not reset it
  lifecycle {
    ignore_changes = [desired_capacity]
  }

  # Servers can only join once their badge and guest list entry exist
  depends_on = [
    aws_eks_access_entry.node,
    aws_iam_role_policy_attachment.node,
  ]
}
# ---------- Core add-ons (kept healthy by EKS) ----------

# vpc-cni gives pods their IPs, kube-proxy routes traffic to services, coredns finds services by name
resource "aws_eks_addon" "core" {
  for_each = toset(["vpc-cni", "kube-proxy", "coredns"])

  cluster_name = aws_eks_cluster.this.name
  addon_name   = each.value

  # EKS already put basic copies in the cluster. This lets the add-on take them over
  resolve_conflicts_on_create = "OVERWRITE"

  # coredns needs a running node, so the servers come first
  depends_on = [aws_autoscaling_group.node]
}

# Role that the EBS CSI driver uses
resource "aws_iam_role" "ebs_csi" {
  name = "${var.name}-ebs-csi"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Principal = { Service = "pods.eks.amazonaws.com" }
    }]
  })
}

# Permission to create and attach EBS disks
resource "aws_iam_role_policy_attachment" "ebs_csi" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
}

# Links the role to the driver's service account
resource "aws_eks_pod_identity_association" "ebs_csi" {
  cluster_name    = aws_eks_cluster.this.name
  namespace       = "kube-system"
  service_account = "ebs-csi-controller-sa"
  role_arn        = aws_iam_role.ebs_csi.arn
}
