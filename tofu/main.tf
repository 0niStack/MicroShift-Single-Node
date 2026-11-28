data "aws_ami" "centos" {
  count       = var.ami_id == "" ? 1 : 0
  most_recent = true
  owners      = ["125523088429"] # CentOS Project

  filter {
    name   = "name"
    values = ["CentOS Stream 9 x86_64 *"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.centos[0].id
}

module "key_pair" {
  source          = "./modules/key-pair"
  key_name        = "${var.name}-key"
  public_key_path = var.public_key_path
}

module "security_group" {
  source                = "./modules/security-group"
  name                  = var.name
  ssh_allowed_cidrs     = var.ssh_allowed_cidrs
  all_tcp_allowed_cidrs = var.all_tcp_allowed_cidrs
}

module "node" {
  source             = "./modules/ec2"
  name               = "${var.name}-node"
  ami_id             = local.ami_id
  instance_type      = var.instance_type
  key_name           = module.key_pair.key_name
  security_group_ids = [module.security_group.id]
  root_volume_size   = var.root_volume_size
  use_elastic_ip     = var.use_elastic_ip
}

resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventory/hosts.ini"
  content = templatefile("${path.module}/templates/inventory.tpl", {
    name             = "${var.name}-node"
    public_ip        = module.node.public_ip
    private_ip       = module.node.private_ip
    ssh_user         = var.ssh_user
    private_key_path = pathexpand(var.private_key_path)
  })
}
