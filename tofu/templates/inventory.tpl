[microshift]
${name} ansible_host=${public_ip} public_ip=${public_ip} private_ip=${private_ip}

[microshift:vars]
ansible_user=${ssh_user}
ansible_ssh_private_key_file=${private_key_path}
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
