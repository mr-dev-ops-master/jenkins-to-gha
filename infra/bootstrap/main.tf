locals {
  acct = data.aws_caller_identity.current.account_id
}

# ---- Least-privilege deploy policy (used by BOTH Jenkins legacy user and GitHub role) ----
data "aws_iam_policy_document" "deploy" {
  statement {
    sid       = "LambdaApp"
    actions   = ["lambda:*"]
    resources = ["arn:aws:lambda:eu-west-2:${local.acct}:function:gha-demo*"]
  }
  statement {
    sid = "LambdaRole"
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:PassRole", "iam:TagRole", "iam:UntagRole",
      "iam:AttachRolePolicy", "iam:DetachRolePolicy", "iam:ListAttachedRolePolicies",
      "iam:ListRolePolicies", "iam:ListInstanceProfilesForRole",
    ]
    resources = ["arn:aws:iam::${local.acct}:role/gha-demo-*"]
  }
  statement {
    sid       = "StateBucketList"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::tfstate-${local.acct}-euw2"]
  }
  statement {
    sid       = "StateObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::tfstate-${local.acct}-euw2/project2/app/*"]
  }
  statement {
    sid       = "StateLock"
    actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem", "dynamodb:DescribeTable"]
    resources = ["arn:aws:dynamodb:eu-west-2:${local.acct}:table/tf-locks"]
  }
}

resource "aws_iam_policy" "deploy" {
  name   = "gha-demo-deploy"
  policy = data.aws_iam_policy_document.deploy.json
}

# ---- GitHub OIDC (the TARGET: short-lived credentials, no stored keys) ----
resource "aws_iam_openid_connect_provider" "github" {
  count           = var.create_oidc_provider ? 1 : 0
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_openid_connect_provider" "existing" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

locals {
  oidc_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.existing[0].arn
}

data "aws_iam_policy_document" "gha_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "gha" {
  name                 = "github-actions-deploy"
  assume_role_policy   = data.aws_iam_policy_document.gha_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "gha" {
  role       = aws_iam_role.gha.name
  policy_arn = aws_iam_policy.deploy.arn
}

# ---- Legacy Jenkins IAM user (the BEFORE: long-lived keys) – key created by script, deleted at the end ----
resource "aws_iam_user" "jenkins" {
  name          = "jenkins-legacy"
  force_destroy = true
}

resource "aws_iam_user_policy_attachment" "jenkins" {
  user       = aws_iam_user.jenkins.name
  policy_arn = aws_iam_policy.deploy.arn
}

output "github_role_arn" {
  value = aws_iam_role.gha.arn
}
