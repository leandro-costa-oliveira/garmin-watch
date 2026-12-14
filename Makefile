.DELETE_ON_ERROR:
FACE ?= mare
DEVICE ?= fenix843mm
SDK ?= $(CURDIR)/.ciq/sdk
KEY ?= $(CURDIR)/.ciq/developer_key.der
PROJECT := faces/$(FACE)
OUTPUT := build/$(FACE)/$(DEVICE)
COMPILER := "$(SDK)/bin/monkeyc" -f "$(PROJECT)/monkey.jungle" -y "$(KEY)" -w -l 3
export LD_LIBRARY_PATH := $(CURDIR)/.ciq/usr/lib/x86_64-linux-gnu$(if $(LD_LIBRARY_PATH),:$(LD_LIBRARY_PATH))

.PHONY: toolchain setup manager simulator check build release sim-build run test lint package

build: check
	$(COMPILER) -d "$(DEVICE)" -o "$(OUTPUT)/$(FACE).prg"

release: check
	$(COMPILER) -d "$(DEVICE)" -r -O 2 -o "$(OUTPUT)/$(FACE)-release.prg"

package: toolchain
	@python3 tools/check_devices.py "$(PROJECT)/manifest.xml"
	@mkdir -p "build/$(FACE)"
	$(COMPILER) -e -r -O 2 -o "build/$(FACE)/$(FACE).iq"

setup:
	./tools/setup.sh
	$(MAKE) "$(KEY)"

manager:
	./tools/setup.sh manager
	.ciq/manager/bin/sdkmanager

simulator:
	"$(SDK)/bin/connectiq"

$(KEY):
	@mkdir -p "$(@D)"
	@umask 077 && openssl genrsa 4096 | openssl pkcs8 -topk8 -nocrypt -outform DER -out "$@"

toolchain: $(KEY)
	@test -x "$(SDK)/bin/monkeyc" || { echo 'Execute make setup ou defina SDK.'; exit 1; }
	@test -f "$(PROJECT)/monkey.jungle" || { echo 'Projeto ausente em $(PROJECT)'; exit 1; }

check: toolchain
	@python3 tools/check_devices.py "$(PROJECT)/manifest.xml" "$(DEVICE)"
	@mkdir -p "$(OUTPUT)"

# The simulator uses upright bitmaps even on devices with a rotated panel (fr920xt).
sim-build: check
	$(COMPILER) -d "$(DEVICE)_sim" -o "$(OUTPUT)/$(FACE)-sim.prg"

run: sim-build
	"$(SDK)/bin/monkeydo" "$(OUTPUT)/$(FACE)-sim.prg" "$(DEVICE)"

lint: check
	$(COMPILER) -d "$(DEVICE)_sim" -t -o "$(OUTPUT)/tests.prg"

test: lint
	./tools/test.sh "$(SDK)/bin/monkeydo" "$(OUTPUT)/tests.prg" "$(DEVICE)" -t
