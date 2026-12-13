.DELETE_ON_ERROR:
FACE ?= mare
DEVICE ?= fenix843mm
SDK ?= $(CURDIR)/.ciq/sdk
KEY ?= $(CURDIR)/.ciq/developer_key.der
PROJECT := faces/$(FACE)
OUTPUT := build/$(FACE)/$(DEVICE)
COMPILER := "$(SDK)/bin/monkeyc" -f "$(PROJECT)/monkey.jungle" -d "$(DEVICE)" -y "$(KEY)" -w -l 3
export LD_LIBRARY_PATH := $(CURDIR)/.ciq/usr/lib/x86_64-linux-gnu$(if $(LD_LIBRARY_PATH),:$(LD_LIBRARY_PATH))

.PHONY: setup manager simulator check build release run test

build: check
	$(COMPILER) -o "$(OUTPUT)/$(FACE).prg"

release: check
	$(COMPILER) -r -O 2 -o "$(OUTPUT)/$(FACE)-release.prg"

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

check: $(KEY)
	@test -x "$(SDK)/bin/monkeyc" || { echo 'Execute make setup ou defina SDK.'; exit 1; }
	@test -f "$(PROJECT)/monkey.jungle" || { echo 'Projeto ausente em $(PROJECT)'; exit 1; }
	@test -f "$$HOME/.Garmin/ConnectIQ/Devices/$(DEVICE)/compiler.json" || { echo 'Instale $(DEVICE) na aba Devices do SDK Manager (make manager).'; exit 1; }
	@mkdir -p "$(OUTPUT)"

run: build
	"$(SDK)/bin/monkeydo" "$(OUTPUT)/$(FACE).prg" "$(DEVICE)"

test: check
	$(COMPILER) -t -o "$(OUTPUT)/tests.prg"
	"$(SDK)/bin/monkeydo" "$(OUTPUT)/tests.prg" "$(DEVICE)" -t
