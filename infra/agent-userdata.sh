#!/usr/bin/env bash
set -Eeuo pipefail
exec > >(tee -a /var/log/worldtime-bootstrap.log) 2>&1
dnf install -y java-21-amazon-corretto-headless git docker jq python3
command -v aws >/dev/null || dnf install -y awscli-2
systemctl enable --now amazon-ssm-agent
systemctl enable --now docker
usermod -aG docker ec2-user
install -d -o ec2-user -g ec2-user /home/ec2-user/jenkins
# The controller launches the agent via SSH. No Jenkins service on this machine.