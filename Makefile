.PHONY: bootstrap build protobuf clean

bootstrap:
	./scripts/bootstrap.sh

protobuf:
	$(MAKE) -C cli compile-protos

build: bootstrap protobuf
	$(MAKE) -C cli turbo

clean:
	$(MAKE) -C cli clean
