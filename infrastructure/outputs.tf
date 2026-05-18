output "ecr_repository_url" {

  description = "ECR repository URL for the application image"

  value = aws_ecr_repository.app.repository_url

}

output "ecr_repository_name" {

  description = "ECR repository name"

  value = aws_ecr_repository.app.name

}
output "alb_dns_name" {

  description = "Public DNS name of the Application Load Balancer"

  value = aws_lb.app.dns_name

}
output "target_group_arn" {

  description = "Target group ARN"

  value = aws_lb_target_group.app.arn

}
output "github_actions_role_arn" {

  value = aws_iam_role.github_actions_role.arn

}
