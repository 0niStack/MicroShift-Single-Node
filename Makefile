export PATH := $(HOME)/ansible-venv/bin:$(PATH)

TOFU    = tofu -chdir=tofu
ANSIBLE = cd ansible && ansible-playbook playbooks/site.yml
SSH     = $$($(TOFU) output -raw ssh_command)
KCFG    = /var/lib/microshift/resources/kubeadmin/kubeconfig

.PHONY: tools init plan apply collections deploy all ip ssh nodes pods kubeconfig destroy

tools:
	./main.sh

init:
	$(TOFU) init

plan:
	$(TOFU) plan

apply:
	$(TOFU) apply -auto-approve

collections:
	cd ansible && ansible-galaxy collection install -r requirements.yml

deploy: collections
	$(ANSIBLE)

all: init apply deploy ip

ip:
	@$(TOFU) output -raw public_ip; echo

ssh:
	$(SSH)

nodes:
	$(SSH) 'sudo kubectl --kubeconfig $(KCFG) get nodes -o wide'

pods:
	$(SSH) 'sudo kubectl --kubeconfig $(KCFG) get pods -A'

kubeconfig:
	@echo "export KUBECONFIG=$$(pwd)/ansible/kubeconfig/microshift.yaml"

destroy:
	$(TOFU) destroy -auto-approve
