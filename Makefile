.PHONY: build run run-serial test
build:
	sudo podman build -t assay-builder .
	mkdir -p out
	sudo podman run --rm --privileged -v "$(CURDIR)/assets:/assets:ro" -v "$(CURDIR)/scripts:/scripts:ro" -v "$(CURDIR)/out:/out" -v assay-cache:/var/cache/pacman/pkg assay-builder bash /scripts/build.sh
run:
	bash scripts/run.sh vnc
run-serial:
	bash scripts/run.sh serial
test:
	python3 scripts/test.py
