variable "name" { type = string }
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "key_name" { type = string }
variable "security_group_ids" { type = list(string) }
variable "root_volume_size" { type = number }
variable "use_elastic_ip" { type = bool }

resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = var.security_group_ids

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = var.name
  }
}

resource "aws_eip" "this" {
  count    = var.use_elastic_ip ? 1 : 0
  domain   = "vpc"
  instance = aws_instance.this.id

  tags = {
    Name = "${var.name}-eip"
  }
}

output "id" {
  value = aws_instance.this.id
}

output "public_ip" {
  value = var.use_elastic_ip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
}

output "private_ip" {
  value = aws_instance.this.private_ip
}
