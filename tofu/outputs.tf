output "public_ip" {
  value = module.node.public_ip
}

output "private_ip" {
  value = module.node.private_ip
}

output "instance_id" {
  value = module.node.id
}

output "ssh_command" {
  value = "ssh -i ${pathexpand(var.private_key_path)} -o StrictHostKeyChecking=no ${var.ssh_user}@${module.node.public_ip}"
}
