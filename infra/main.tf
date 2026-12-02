
resource "aws_instance" "jenkins_app_controller" {
  ami                    = local.ami
  instance_type          = var.controller_instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.controller.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2["controller"].name

  user_data = file("${path.module}/jenkins-userdata.sh")

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 25
    encrypted   = true
  }

  tags = {
    Name = "${local.name}-controller"
  }

  depends_on = [
    aws_route_table_association.public,
    aws_iam_role_policy_attachment.ssm,
    aws_vpc_security_group_egress_rule.out
  ]
}

resource "aws_instance" "jenkins_app_agent" {
  ami                    = local.ami
  instance_type          = var.agent_instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public[1].id
  vpc_security_group_ids = [aws_security_group.agent.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2["agent"].name

  user_data = file("${path.module}/agent-userdata.sh")

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 40
    encrypted   = true
  }

  tags = {
    Name = "${local.name}-agent"
  }

  depends_on = [
    aws_route_table_association.public,
    aws_iam_role_policy_attachment.ssm,
    aws_vpc_security_group_egress_rule.out,
    aws_iam_role_policy.agent_deploy
  ]
}

