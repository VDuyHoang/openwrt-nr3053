PWD := $(shell pwd)
DIRNAME := $(shell dirname "$(PWD)")
PROJECT := openwrt-nr3053
tar:
	tar --exclude=usr/bin/* --exclude=/openwrt/* --exclude=backup/*.bin --exclude=$(PROJECT).* \
	-C "$(DIRNAME)" -cvf $(PROJECT).tar "$(PROJECT)"