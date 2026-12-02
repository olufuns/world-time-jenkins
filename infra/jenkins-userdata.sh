#!/usr/bin/env bash
set -Eeuo pipefail
exec > >(tee -a /var/log/worldtime-bootstrap.log) 2>&1
dnf install -y java-21-amazon-corretto-headless git wget
wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
dnf install -y jenkins
systemctl enable --now amazon-ssm-agent
systemctl enable --now jenkins