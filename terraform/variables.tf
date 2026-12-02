variable "aws_profile" {
  description = "Named AWS CLI profile used by Terraform."
  type        = string
  default     = "trist-lab"
}

variable "aws_region" {
  description = "AWS region where the infrastructure will be created."
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Prefix used for resource names and tags."
  type        = string
  default     = "cloudflow-lab"
}

variable "instance_type" {
  description = "EC2 instance type. Confirm Free Tier eligibility in the AWS console."
  type        = string
  default     = "t3.micro"
}

variable "dockerhub_username" {
  description = "Docker Hub username that owns the cloudflow image."
  type        = string

  validation {
    condition     = length(trimspace(var.dockerhub_username)) > 0
    error_message = "dockerhub_username must not be empty."
  }
}

variable "ssh_cidr" {
  description = "Public IPv4 address allowed to use SSH, written as a /32 CIDR."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && endswith(var.ssh_cidr, "/32")
    error_message = "ssh_cidr must be a valid single-host IPv4 CIDR, for example 203.0.113.10/32."
  }
}

variable "ssh_public_key_path" {
  description = "Path to the public SSH key registered in AWS."
  type        = string
  default     = "~/.ssh/cloudflow-lab.pub"
}

variable "ssh_public_key" {
  description = "Public SSH key content used in CI; local runs fall back to ssh_public_key_path."
  type        = string
  default     = ""

  validation {
    condition     = var.ssh_public_key == "" || startswith(trimspace(var.ssh_public_key), "ssh-")
    error_message = "ssh_public_key must be empty or contain an OpenSSH public key."
  }
}
