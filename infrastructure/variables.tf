variable "aws_region" {

  description = "AWS region for all resources"

  type = string

  default = "us-east-1"

}

variable "project_name" {

  description = "Project name used for naming AWS resources"

  type = string

  default = "enterprise-cicd-platform"

}

variable "environment" {

  description = "Deployment environment"

  type = string

  default = "dev"

}
variable "github_repo" {

  description = "GitHub repository allowed to assume the GitHub Actions role"

  type = string

  default = "Jordanwray24/enterprise-cicd-platform"

}
