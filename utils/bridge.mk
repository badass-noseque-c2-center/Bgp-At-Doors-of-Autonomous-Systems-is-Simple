include $(ROOT)/.bridge
include $(ROOT)/$(UTILS_DIR)/utils.mk

comma := ,

define arg
$(strip $(word $1, $(subst :, ,$2)))
endef

.PHONY: bridge
bridge:
	echo "Bridge the following connections: $(BRIDGE)"
	@$(foreach CONN,$(subst $(comma), ,$(BRIDGE)), \
		$(call bridge_connection,$(call arg,1,$(CONN)),$(call arg,2,$(CONN)),$(call arg,3,$(CONN))) \
	)