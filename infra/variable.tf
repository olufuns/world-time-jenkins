
variable "region" {
  type        = string
  default     = "eu-west-2"
  description = "AWS London region."
}

variable "name" {
  type        = string
  default     = "worldtime"
  description = "World Time Studio project name."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,14}$", var.name))
    error_message = "Use 2-15 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "controller_instance_type" {
  type        = string
  default     = "t3.medium"
  description = "Jenkins controller instance type."
}

variable "agent_instance_type" {
  type        = string
  default     = "t3.large"
  description = "Jenkins build agent instance type."
}

variable "key_name" {
  type        = string
  description = "Existing EC2 key pair in the London region."
}

variable "ami_id" {
  type        = string
  default     = null
  description = "Optional Amazon Linux 2023 x86_64 AMI override."
}

variable "vpc_cidr" {
  type        = string
  default     = "10.42.0.0/16"
  description = "CIDR block for the Worldtime project VPC."
}

variable "admin_cidr" {
  type        = string
  default     = null
  description = "Administrator public IPv4 address with /32."

  validation {
    condition     = var.admin_cidr == null ? true : can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32")
    error_message = "Use a single IPv4 address with /32."
  }
}

variable "zone_id" {
  type        = string
  default     = null
  description = "Public Route 53 hosted zone ID."
}

variable "domain_name" {
  type        = string
  default     = null
  description = "Jenkins controller domain name."
}

variable "app_domain" {
  type        = string
  default     = null
  description = "World Time Studio application domain name."
}
