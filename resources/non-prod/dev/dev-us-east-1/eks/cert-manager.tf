# Find our existing public hosted zone
data "aws_route53_zone" "cert_manager" {
  name         = "infra26a.com."
  private_zone = false
}

# IAM role for cert-manager
resource "aws_iam_role" "cert_manager" {
  name = "${module.eks.cluster_name}-cert-manager"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]

      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-name"           = module.eks.cluster_name
          "aws:RequestTag/kubernetes-namespace"       = "cert-manager"
          "aws:RequestTag/kubernetes-service-account" = "cert-manager"
        }
      }
    }]
  })
}

# Permissions for DNS-01 validation
resource "aws_iam_role_policy" "cert_manager" {
  name = "CertManagerDNS01"
  role = aws_iam_role.cert_manager.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = ["route53:GetChange"]
        Resource = "arn:aws:route53:::change/*"
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListResourceRecordSets"]
        Resource = data.aws_route53_zone.cert_manager.arn
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ChangeResourceRecordSets"]
        Resource = data.aws_route53_zone.cert_manager.arn

        Condition = {
          "ForAllValues:StringEquals" = {
            "route53:ChangeResourceRecordSetsRecordTypes" = ["TXT"]
          }
          "ForAllValues:StringLike" = {
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = [
              "_acme-challenge.infra26a.com",
              "_acme-challenge.*.infra26a.com"
            ]
          }
        }
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZonesByName"]
        Resource = "*"
      }
    ]
  })
}

# Connect Kubernetes ServiceAccount to AWS IAM role
resource "aws_eks_pod_identity_association" "cert_manager" {
  cluster_name    = module.eks.cluster_name
  namespace       = "cert-manager"
  service_account = "cert-manager"
  role_arn        = aws_iam_role.cert_manager.arn

  depends_on = [
    aws_eks_addon.pod_identity,
    aws_iam_role_policy.cert_manager
  ]
}