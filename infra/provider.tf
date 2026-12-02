terraform {
  required_version = ">= 1.10, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
  backend "s3" {
    bucket = "morays-terraform-state"
    key    = "world-time/terraform.tfstate"
    region = "eu-west-2"
  }
}
provider "aws" {
  region = var.region
  default_tags {
    tags = { BillingID = "Platform", Project = "WorldTimeJenkins", terraform = "true" }
  }
}