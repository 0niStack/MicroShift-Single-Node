variable "name" { type = string }
variable "ssh_allowed_cidrs" { type = list(string) }
variable "all_tcp_allowed_cidrs" { type = list(string) }

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "this" {
  name_prefix = "${var.name}-"
  description = "MicroShift single node: SSH + TCP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  ingress {
    description = "All TCP"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = var.all_tcp_allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

output "id" {
  value = aws_security_group.this.id
}
