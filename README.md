# MicroShift (single node) with OpenTofu & Ansible

Non-HA version of `0niStack/MicroShift-HA-Deployment`: **one** CentOS Stream 9
EC2 VM running community MicroShift (microshift-io, OKD payload, no Red Hat
subscription or pull secret). No second node, no keepalived, no VIP, no IAM role.

## Structure

```
microshift-opentofu-ansible/
├── main.sh                 # installs OpenTofu + Ansible on the control machine
├── Makefile
├── tofu/                   # key pair, security group, EC2 (+ optional EIP), inventory
│   └── modules/{key-pair,security-group,ec2}
└── ansible/
    ├── group_vars/all.yml
    ├── playbooks/site.yml
    └── roles/{common,microshift}
```

## Usage

```bash
./main.sh                    # OpenTofu + Ansible (or: ./main.sh tofu | ./main.sh ansible)
source ~/.bashrc             # picks up ~/ansible-venv/bin

cp tofu/terraform.tfvars.example tofu/terraform.tfvars   # key paths, CIDRs
make all                     # init, apply, collections, deploy, print IP

make nodes                   # kubectl get nodes (over SSH)
make pods
make ssh
export KUBECONFIG=$PWD/ansible/kubeconfig/microshift.yaml   # local kubectl
make destroy
```

## Notes

- `main.sh` keeps the Debian Bullseye archive.debian.org workaround; on other
  Debian/Ubuntu releases it skips that step. Bullseye ships Python 3.9, so pip
  installs ansible-core 2.15 (2.16+ needs Python 3.10+). This project works with it.
- The API certificate includes the public and private IP as SANs, which is why
  the Elastic IP is on by default (`use_elastic_ip = false`: IP changes on stop/start).
- `quickrpm.sh` installs firewalld rules, a loop-file LVM volume group and
  changes resolver settings that take full effect after the next reboot.
  Ports 6443/80/443 are pre-opened in firewalld for that case.
- Pin a version with `microshift_tag` in `ansible/group_vars/all.yml`.
- Default security group opens all TCP to `0.0.0.0/0`: restrict the CIDRs.
- Not tested against live AWS. If the AMI lookup returns nothing, set `ami_id`.
