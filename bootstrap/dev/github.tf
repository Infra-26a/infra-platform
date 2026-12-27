# Lets GitHub Actions sign in to AWS without access keys
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# Role that GitHub uses to run "terraform plan"
resource "aws_iam_role" "github_plan" {
  name = "github-terraform-plan"

  # Only pull requests in our infra-platform repo can use this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:Infra-26a@372810569/infra-platform@1510090864:pull_request"
        }
      }
    }]
  })
}

# Read only: plan can look at AWS, but cannot change anything
resource "aws_iam_role_policy_attachment" "github_plan" {
  role       = aws_iam_role.github_plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Role that GitHub uses to run "terraform apply"
resource "aws_iam_role" "github_apply" {
  name = "github-terraform-apply"

  # Only the main branch in our infra-platform repo can use this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:Infra-26a@372810569/infra-platform@1510090864:ref:refs/heads/main"
        }
      }
    }]
  })
}

# Full access, because apply creates all kinds of resources, including IAM roles for EKS
resource "aws_iam_role_policy_attachment" "github_apply" {
  role       = aws_iam_role.github_apply.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
