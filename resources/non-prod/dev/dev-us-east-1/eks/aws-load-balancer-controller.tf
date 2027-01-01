# Flux manages the matching ServiceAccount in kube-system.
locals {
  controller_service_account = "aws-load-balancer-controller"
  controller_namespace       = "kube-system"
}

resource "aws_iam_role" "load_balancer_controller" {
  name = "${module.eks.cluster_name}-load-balancer-controller"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-name"           = module.eks.cluster_name
          "aws:RequestTag/kubernetes-namespace"       = local.controller_namespace
          "aws:RequestTag/kubernetes-service-account" = local.controller_service_account
        }
      }
    }]
  })
}

# https://github.com/kubernetes-sigs/aws-load-balancer-controller/blob/v3.8.0/docs/install/iam_policy.json
resource "aws_iam_role_policy" "load_balancer_controller" {
  name   = "AWSLoadBalancerController"
  role   = aws_iam_role.load_balancer_controller.id
  policy = file("${path.module}/aws-load-balancer-controller-policy.json")
}

resource "aws_eks_pod_identity_association" "load_balancer_controller" {
  cluster_name    = module.eks.cluster_name
  namespace       = local.controller_namespace
  service_account = local.controller_service_account
  role_arn        = aws_iam_role.load_balancer_controller.arn

  depends_on = [aws_eks_addon.pod_identity, aws_iam_role_policy.load_balancer_controller]
}
