ifndef HYBRID_DIR
	HYBRID_DIR := $(realpath ../../..)
	APP_DIR := $(realpath .)
	PATH := $(PATH):$(APP_DIR)/install/bin
	export PATH APP_DIR HYBRID_DIR
endif

ifeq ($(notdir $(APP_DIR)),base)
	$(error Please do not build in the base directory. Copy the contents to a new location and build there.)
endif

all: tractor-json-h_flipper_test

# Target definitions
include $(HYBRID_DIR)/scripts/Makefile.in

build/tractor-json-h_flipper_test/Makefile: | build
	cd build && cp -r $(HYBRID_DIR)/archives/tractor-json-h_flipper_test .

unpack: build/tractor-json-h_flipper_test/Makefile

tractor-json-h_flipper_test: build/tractor-json-h_flipper_test/Makefile
	CC=$(CC) CXX=$(CXX) LD=$(LD) \
		CPPFLAGS="$(CPPFLAGS)" \
		CFLAGS="$(CFLAGS)" \
		LDFLAGS="$(LDFLAGS)" \
		$(MAKE) -C build/tractor-json-h_flipper_test
	PREFIX=$(APP_DIR)/install \
		$(MAKE) -C build/tractor-json-h_flipper_test install
