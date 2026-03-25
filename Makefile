.PHONY: build test

build:
	$(MAKE) -C container build

test:
	$(MAKE) -C server test
	$(MAKE) -C container test
