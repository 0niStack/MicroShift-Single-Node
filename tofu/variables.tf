variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "microshift"
}

variable "instance_type" {
  description = "MicroShift needs at least 2 vCPU / 2 GB RAM"
  type        = string
  default     = "t3.medium"
}

variable "root_volume_size" {
  type    = number
  default = 30
}

variable "ami_id" {
  description = "Leave empty to look up the latest CentOS Stream 9 AMI"
  type        = string
  default     = ""
}

variable "ssh_user" {
  type    = string
  default = "ec2-user"
}

variable "public_key_path" {
  description = "Existing public key to import as the EC2 key pair"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "private_key_path" {
  description = "Matching private key, written into the Ansible inventory"
  type        = string
  default     = "~/.ssh/id_ed25519"
}

variable "ssh_allowed_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "all_tcp_allowed_cidrs" {
  description = "CIDRs allowed on all TCP ports (API 6443, ingress 80/443, NodePorts)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "use_elastic_ip" {
  description = "Keep a stable public IP (the API certificate SAN depends on it)"
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = { Project = "microshift", ManagedBy = "opentofu" }
}
