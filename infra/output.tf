output "controller_id" { value = aws_instance.jenkins_app_controller.id }
output "agent_id" { value = aws_instance.jenkins_app_agent.id }
output "agent_private_ip" { value = aws_instance.jenkins_app_agent.private_ip }
output "jenkins_url" { value = local.jenkins_https ? "https://${var.domain_name}" : "http://localhost:8080" }
output "app_url" { value = local.app_https ? "https://${var.app_domain}" : "http://${aws_lb.app.dns_name}" }
output "cluster_name" { value = aws_ecs_cluster.main.name }
output "ecr_repositories" { value = { for k, v in aws_ecr_repository.service : k => v.repository_url } }
output "region" { value = var.region }
