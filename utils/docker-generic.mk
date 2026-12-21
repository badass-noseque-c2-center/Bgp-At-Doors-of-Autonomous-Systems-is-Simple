build:
	docker build -t $(NAME) .
	echo "HOSTNAME=$(NAME)\n"\
	"GATEWAY=$(GATEWAY)\n"\
	"ADDRESS=$(ADDRESS)\n"\
	"MASK=$(MASK)\n"\
	"SSH_PORT=$(SSH_PORT)"\
	> $(ROOT)/$(NAME).env

# This machines will need network capabilites. But since it is running inside a VM
# for simplicity --privileged is used.
debug: build clean
	docker run --rm -d \
	--cap-add=NET_ADMIN \
	--cap-add=NET_RAW \
	--cap-add=SYS_ADMIN \
	--cap-add=NET_BIND_SERVICE \
	--env NAME=$(NAME) \
	--env ADDRESS=$(ADDRESS) \
	--env SSH_PORT=$(SSH_PORT) \
	--env BRIDGE_PORT=$(BRIDGE_PORT) \
	--sysctl net.ipv4.ip_forward=1 \
	--name $(NAME)  \
	--hostname $(NAME)  \
	-p $(SSH_PORT):$(SSH_PORT) \
	$(NAME):latest

clean:
	docker container rm -f $(NAME)
