variable "key_name" { type = string }
variable "public_key_path" { type = string }

resource "aws_key_pair" "this" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.public_key_path))
}

output "key_name" {
  value = aws_key_pair.this.key_name
}
