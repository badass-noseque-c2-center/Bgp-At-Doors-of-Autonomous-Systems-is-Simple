ROOT = .
UTILS_DIR = utils

include $(ROOT)/$(UTILS_DIR)/utils.mk
include $(ROOT)/$(UTILS_DIR)/bridge.mk

## ###################################################################
## DOCKER VARS
## ###################################################################
IMAGES := $(notdir $(wildcard $(ROOT)/images/*))
BRIDGED_PORTS := $(shell jq -c '.[].BRIDGE_PORT' $(BRIDGE_CONF))
GATEWAY ?= 10.0.10.1
MASK ?= 255.255.255.0
TAP_INTERFACE ?= tap0

## ###################################################################
## VM VARS
## ###################################################################
VM ?= qemu-system-x86_64
VM_IMAGE_LINK ?= https://releases.ubuntu.com/24.04.4/ubuntu-24.04.4-desktop-amd64.iso
VM_IMAGE ?= $(ROOT)/$(notdir $(VM_IMAGE_LINK))
VM_DRIVE ?= $(ROOT)/ubuntu.qcow2
VM_MOUNT ?= $(ROOT)
VM_MOUNT_TAG ?= resources
VM_CREATE_FLAGS =  -cdrom  $(VM_IMAGE)
VM_FLAGS =	-enable-kvm \
	        -m 4096 \
			-smp 4 \
	        -drive file=$(VM_DRIVE),if=virtio,format=qcow2 \
			-virtfs local,path=$(VM_MOUNT),mount_tag=$(VM_MOUNT_TAG),security_model=mapped-xattr \
	        -cpu host \
	        -machine q35 \
	        -device virtio-vga \
	        -display gtk \
			-nic user,hostfwd=tcp::2222-:22$(subst $(space),,$(foreach port,$(BRIDGED_PORTS),,hostfwd=tcp::$(port)-:$(port)))

export MASK UTILS_DIR GATEWAY

check-host:
	@if ! ip addr show tap0 | grep -q $(GATEWAY); then \
		echo "Host is not configured! Run 'make setup-host'."; \
		exit 1; \
	fi

setup-host:
	chmod +x $(ROOT)/$(UTILS_DIR)/setup-host.sh
	MY_USER=$(USER) $(ROOT)/$(UTILS_DIR)/setup-host.sh $(GATEWAY) $(MASK) $(TAP_INTERFACE)

# Two options for this target: vm-start vm-create
vm-start vm-create: vm-%: | $(VM_DRIVE) $(VM_IMAGE)
	$(VM) $(VM_FLAGS) $(if $(findstring create,$*),$(VM_CREATE_FLAGS))

mount-host:
	@echo "sudo mount -t 9p -o trans=virtio,version=9p2000.L $(VM_MOUNT_TAG) /mnt/$(VM_MOUNT_TAG)"

$(VM_DRIVE):
	qemu-img create -f qcow2 $@ 30G

$(VM_IMAGE):
	wget $(VM_IMAGE_LINK)

build-all:
	@jq -c '.[]' $(BRIDGE_CONF) | while read -r conn; do \
		type=$$(echo "$$conn" | jq -r '.TYPE'); \
		name=$$(echo "$$conn" | jq -r '.NAME'); \
		addr=$$(echo "$$conn" | jq -r '.ADDRESS'); \
		bridge_port=$$(echo "$$conn" | jq -r '.BRIDGE_PORT'); \
		ssh_port=$$(echo "$$conn" | jq -r '.SSH_PORT'); \
		script=$$(echo "$$conn" | jq -r '.SCRIPT'); \
		$(MAKE) build-$$type \
		NAME=$$name \
		ADDRESS=$$addr \
		SSH_PORT=$$ssh_port \
		SCRIPT=$(ROOT)/$$script \
		BRIDGE_PORT=$$bridge_port; \
	done

build-%: check-host
	if [ -f $(SCRIPT) ]; then \
		cp -f $(SCRIPT) $(ROOT)/images/$*/net-config.sh; \
	else \
		echo "" > $(ROOT)/images/$*/net-config.sh; \
	fi
	$(MAKE) -C $(ROOT)/images/$* build \
	ROOT=../.. \
	NAME=$(NAME) \
	ADDRESS=$(ADDRESS) \
	SSH_PORT=$(SSH_PORT) \
	BRIDGE_PORT=$(BRIDGE_PORT)

debug-%:
	$(MAKE) -C $(ROOT)/images/$* debug \
	ROOT=../.. \
	NAME=$(NAME) \
	ADDRESS=localhost \
	SSH_PORT=$(SSH_PORT) \
	BRIDGE_PORT=$(BRIDGE_PORT)

clean-%:
	$(MAKE) -C $(ROOT)/images/$* clean ROOT=../.. NAME=$(NAME)

.PHONY: build debug setup-host mount-host

.DEFAULT:
	@echo 'Docker image creation for router & host &&  network configuration'

	@echo "build[-pc|router]:         Build router and/or host images."
	@echo "debug[-pc|router]:         Build router and/or host images in debug mode."
	@echo "clean-[pc|router]:         Remove router or host image"
	@echo "setup-host:                Install necessary dependences into host."
	@echo "vm-start:                  Start VM (define IMAGES variable with number or conns to bridge, default 2)"
	@echo "bridge:                    Bridge connections defined in .bridge file"
	@echo "mount-host:                Print mount command"

