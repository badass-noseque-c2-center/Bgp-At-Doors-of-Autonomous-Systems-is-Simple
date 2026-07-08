#include $(ROOT)/.bridge
include $(ROOT)/$(UTILS_DIR)/utils.mk

BRIDGE_CONF?=$(ROOT)/.bridge
BRIDGE_CONNS:=$(shell jq -c '.[]' $(BRIDGE_CONF))

.PHONY: bridge
bridge: check-host
	@echo "Bridge the following connections:"
	@jq -c '.[]' $(BRIDGE_CONF) | while read -r conn; do\
		addr=$(BASE_ADDRESS)$$(echo "$$conn" | jq -r '.ADDR'); \
		bridge_port=$$(echo "$$conn" | jq -r '.BRIDGE_PORT'); \
		ssh_port=$$(echo "$$conn" | jq -r '.ADDR_PORT'); \
		MATCHED_PID=$$(ss -lptn | awk -F',pid=|,' '/:$$bridge_port/{print $$bridge_port}'); \
		if [ -n "$$MATCHED_PID" ];\
			then kill -9 $$MATCHED_PID; \
		fi;\
		echo "socat TCP-LISTEN:$$bridge_port,fork TCP:$$addr:$$ssh_port";\
		socat TCP-LISTEN:$$bridge_port,fork TCP:$$addr:$$ssh_port &\
	done