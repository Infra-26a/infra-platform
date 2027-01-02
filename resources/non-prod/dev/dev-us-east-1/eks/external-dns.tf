# Find our existing public hosted zone
data "aws_route53_zone" "external_dns" {
  name         = "infra26a.com."
  private_zone = false
}

# IAM role for ExternalDNS
resource "aws_iam_role" "external_dns" {
  name = "${module.eks.cluster_name}-external-dns"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-name"           = module.eks.cluster_name
          "aws:RequestTag/kubernetes-namespace"       = "external-dns"
          "aws:RequestTag/kubernetes-service-account" = "external-dns"
        }
      }
    }]
  })
}

# Permissions to manage DNS records
resource "aws_iam_role_policy" "external_dns" {
  name = "ExternalDNS"
  role = aws_iam_role.external_dns.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets",
          "route53:ListTagsForResources"
        ]
        Resource = data.aws_route53_zone.external_dns.arn
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZones"]
        Resource = "*"
      }
    ]
  })
}

# Associate the Kubernetes ServiceAccount with the IAM role
resource "aws_eks_pod_identity_association" "external_dns" {
  cluster_name    = module.eks.cluster_name
  namespace       = "external-dns"
  service_account = "external-dns"
  role_arn        = aws_iam_role.external_dns.arn

  depends_on = [
    aws_eks_addon.pod_identity,
    aws_iam_role_policy.external_dns
  ]
}