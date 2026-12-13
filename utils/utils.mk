space = $() $()

check_defined = $(foreach var,$(sort $(strip $(1))),$(if $(value $(var)),,$(error Undefined variable: $(var))))

# Genetate a list of ports n times where n is the lenght of the list
# 1 -> list of items
# 2 -> base port
sum_ports = $(shell i=$(2); for item in $(1); do echo $$i; i=$$(($$i+1)); done)
