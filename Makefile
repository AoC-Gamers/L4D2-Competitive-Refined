ifeq ($(OS),Windows_NT)
HOST_PLATFORM := win
PYTHON ?= python
else ifeq ($(shell uname -s),Linux)
HOST_PLATFORM := linux
PYTHON ?= python3
else
$(error Unsupported build host. Use Linux or Windows)
endif

.PHONY: build build-smx build-extensions build-metamod build-vsp
.PHONY: deps deps-smx deps-extensions deps-metamod deps-vsp

build: build-smx build-extensions build-metamod build-vsp
deps: deps-smx deps-extensions deps-metamod deps-vsp
	@$(PYTHON) -m scripts.deps.sourcemod "$(HOST_PLATFORM)" metamod

deps-smx:
	@$(PYTHON) -m scripts.deps.sourcemod "$(HOST_PLATFORM)" deps

EXTENSION_SDKS := sourcepawn $(if $(filter linux,$(HOST_PLATFORM)),safetyhook)

deps-extensions: sdk-engine sdk-sourcemod
	@$(PYTHON) scripts/deps/native.py $(EXTENSION_SDKS)

deps-metamod: sdk-engine

deps-vsp: sdk-engine sdk-sourcemod

# Make runs each shared prerequisite once, including parallel builds.
.PHONY: sdk-engine sdk-sourcemod check-engine check-sourcemod
sdk-engine:
	@$(PYTHON) scripts/deps/native.py hl2sdk metamod-source

sdk-sourcemod:
	@$(PYTHON) scripts/deps/native.py sourcemod amtl

check-engine:
	@$(PYTHON) scripts/deps/native.py --check hl2sdk metamod-source

check-sourcemod:
	@$(PYTHON) scripts/deps/native.py --check sourcemod amtl

build-smx:
	@$(PYTHON) -m scripts.deps.sourcemod "$(HOST_PLATFORM)" build

build-extensions: check-engine check-sourcemod
	@$(PYTHON) scripts/deps/native.py --check $(EXTENSION_SDKS)
	@$(PYTHON) -m scripts.build.native extensions

build-metamod: check-engine
	@$(PYTHON) -m scripts.build.native metamod

build-vsp: check-engine check-sourcemod
	@$(PYTHON) -m scripts.build.native vsp

.PHONY: validate-cfg package validate-artifact test-linux-compat
validate-cfg:
	@$(PYTHON) -m unittest discover -s tests -p "test_cfg.py"

package: build
	@$(PYTHON) -m scripts.package.artifact create

validate-artifact:
	@$(PYTHON) -m scripts.package.artifact validate

test-linux-compat:
	@bash scripts/ci/test-linux-compat.sh

.PHONY: test-confogl
test-confogl:
	@$(PYTHON) -m unittest discover -s tests -p "test_confogl.py" -v

.PHONY: test-hibernation
test-hibernation:
	@$(PYTHON) -m unittest discover -s tests -p "test_hibernation.py" -v
