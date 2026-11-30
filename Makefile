#
# Makefile for building IoT-LAB images and packages
#
#

TARGET ?= rpi5

IMAGES = iotlab-image-gateway

EXTRA_BUILDS =

# Define variables specific to the given target
ifeq ($(TARGET), a8)
  BUILD_DIR = build-a8
  TARGET_ARCH = cortexa8hf-neon
  TARGET_IMG = var-som-am35
  KERNEL_IMG = uImage
  # The bootloader stays in the board NAND, it is not rebuilt.
  BUILD_BOOTLOADER = 0

  # Open A8 Linux node images, used by the experiments
  IMAGES += iotlab-image-open-a8
  IMAGES += iotlab-image-open-a8-autotest

  # Use a mapping between image target of make with image name in yocto
  iotlab-image-gateway = iotlab-image-gateway
  iotlab-image-open-a8 = iotlab-image-open-a8
  iotlab-image-open-a8-autotest = iotlab-image-open-a8-autotest

  # We also build a mtd-rw version of the kernel for A8
  EXTRA_BUILDS = build-kernel-mtd-rw
else ifeq ($(TARGET), rpi2)
  BUILD_DIR = build-rpi2
  TARGET_ARCH = cortexa7t2hf-neon-vfpv4
  TARGET_IMG = raspberrypi2
  KERNEL_IMG = zImage
  BUILD_BOOTLOADER = 1

  # Use a mapping between image target of make with image name in yocto
  iotlab-image-gateway = iotlab-image-gateway-rpi2
else ifeq ($(TARGET), rpi3)
  BUILD_DIR = build-rpi3
  TARGET_ARCH = cortexa7t2hf-neon-vfpv4
  TARGET_IMG = raspberrypi3
  KERNEL_IMG = zImage
  BUILD_BOOTLOADER = 1

  # Use a mapping between image target of make with image name in yocto
  iotlab-image-gateway = iotlab-image-gateway-rpi3
else ifeq ($(TARGET), rpi4)
  BUILD_DIR = build-rpi4
  TARGET_ARCH = cortexa7t2hf-neon-vfpv4
  TARGET_IMG = raspberrypi4
  KERNEL_IMG = zImage
  BUILD_BOOTLOADER = 1

  # Use a mapping between image target of make with image name in yocto
  iotlab-image-gateway = iotlab-image-gateway-rpi4
else ifeq ($(TARGET), rpi5)
  BUILD_DIR = build-rpi5
  TARGET_ARCH = cortexa76
  TARGET_IMG = raspberrypi5
  KERNEL_IMG = Image
  # rpi5 doesn't build/deploy U-Boot: mainline has no working RP1 Ethernet
  # driver, so RPI_USE_U_BOOT is disabled for this machine (see
  # meta-iotlab's iotlab.conf) and netboot goes through the RPi5
  # firmware/EEPROM instead.
  BUILD_BOOTLOADER = 0

  # Use a mapping between image target of make with image name in yocto
  iotlab-image-gateway = iotlab-image-gateway-rpi5
else
  $(error Unsupported target, '$(TARGET)')
endif

PKGS_DIR = $(BUILD_DIR)/tmp/deploy/ipk/$(TARGET_ARCH)
IMGS_DIR = $(BUILD_DIR)/tmp/deploy/images/$(TARGET_IMG)

.PHONY: init submodules $(BUILD_DIR)/conf/local.conf

ifeq (0,$(BUILD_IN_DOCKER))
  # BUILD_IN_DOCKER set to 0 means we are running inside the container
  IN_DOCKER = 1
endif

# only init when not in docker
init: $(if $(IN_DOCKER),,submodules $(BUILD_DIR)/conf/local.conf)

$(BUILD_DIR)/conf/local.conf:
	sed -i "s/^BB_NUMBER_THREADS.*$$/BB_NUMBER_THREADS ?= \"$$(( $$(nproc) * 2 ))\"/" $@
	sed -i "s/^PARALLEL_MAKE.*$$/PARALLEL_MAKE ?= \"-j $$(( $$(nproc) * 2 ))\"/"      $@
ifdef BUILD_DOWNLOAD_DIR
	sed -i "s/^\DL_DIR.*$$/DL_DIR ?= \"$(subst /,\/,$(BUILD_DOWNLOAD_DIR))\/downloads\"/" $@
endif

# The sub-modules are checked out on the commits recorded in this
# repository. SUBMODULES_REMOTE=1 moves them to the latest commit of their
# branch (.gitmodules) instead, to try an upstream update.
SUBMODULES_REMOTE ?= 0

submodules:
	git submodule update --init --force $(if $(filter 1,$(SUBMODULES_REMOTE)),--remote,)

# # # # # # # # # # # # # # # # # # # # #
# Building images and packages targets  #
# # # # # # # # # # # # # # # # # # # # #

.PHONY: target-info build-all build-img-% iotlab-image-%

target-info:
	@echo Using target: $(TARGET)
	@echo ""
	@echo "Available image targets:"
	@for img in $(IMAGES); do echo "  - $$img"; done;
	@if [ ! -z "$(EXTRA_BUILDS)" ]; \
	then \
	echo ""; \
	echo "Other build targets:"; \
	for target in $(EXTRA_BUILDS); do echo "  - $$target"; done; \
	fi

build-all: $(IMAGES) $(EXTRA_BUILDS)

$(IMAGES): %: build-img-% clean-img-%

DOCKER_IMAGE ?= fitiotlab/iot-lab-yocto
DOCKER_IMAGE_VERSION ?= latest
# Use BUILD_IN_DOCKER=0 env to disable build in docker for sub-make, to avoid
# recursive calls to docker
DOCKER_CMD = docker run --rm --hostname yocto       \
    --security-opt apparmor=unconfined              \
    -v $(shell pwd):/shared                         \
    $(if $(BUILD_DOWNLOAD_DIR),-v $(BUILD_DOWNLOAD_DIR):$(BUILD_DOWNLOAD_DIR),) \
    -e BUILD_IN_DOCKER=0                            \
    -e TARGET=$(TARGET)                             \
    -u $(shell id -u):$(shell id -g)                \
    $(DOCKER_IMAGE):$(DOCKER_IMAGE_VERSION)

# Build the Dockerfile locally under the same tag DOCKER_CMD uses, so
# `docker run` picks up the local image instead of pulling from the
# registry (docker only pulls when no local image matches the tag).
.PHONY: docker-build
docker-build:
	docker image build . -t $(DOCKER_IMAGE):$(DOCKER_IMAGE_VERSION)

.PHONY: build-pkg-%
build-pkg-%: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# build package
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -k $*"
	@echo ""
	@echo ""
	@echo "$*: ipk package files (if any) should be found here:"
	@ls $(PKGS_DIR)/$** 2>/dev/null || \
		echo "  (none - $* may be a deploy-only recipe; check $(IMGS_DIR)/ instead)"
endif

.PHONY: build-pkg-%-native
build-pkg-%-native: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# build native package
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -k $*-native"
endif

.PHONY: clean-pkg-%
clean-pkg-%: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# clean package
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -c cleanall $*"
endif

.PHONY: build-uboot
build-uboot: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else ifeq (0,$(BUILD_BOOTLOADER))
	@echo "$(TARGET) doesn't use U-Boot, nothing to build."
else
	@# build u-boot
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -k virtual/bootloader"
	@echo ""
	@echo ""
	@echo "u-boot files should be found here:"
	@ls $(IMGS_DIR)/u-boot*
endif

.PHONY: clean-uboot
clean-uboot: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else ifeq (0,$(BUILD_BOOTLOADER))
	@echo "$(TARGET) doesn't use U-Boot, nothing to clean."
else
	@# clean u-boot
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -c cleanall virtual/bootloader"
endif

.PHONY: build-kernel
build-kernel: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# build kernel
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -k virtual/kernel"
	@echo ""
	@echo ""
	@echo "$*" Kernel files should be found here:
	@ls $(IMGS_DIR)/$(KERNEL_IMG)*
endif

.PHONY: build-kernel-mtd-rw
build-kernel-mtd-rw: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# build the kernel with writable NAND partitions
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); MACHINE=$(TARGET_IMG)-mtd-rw bitbake -k virtual/kernel"
	@echo ""
	@echo ""
	@echo "mtd-rw kernel files should be found here:"
	@ls $(IMGS_DIR)-mtd-rw/$(KERNEL_IMG)*
endif

.PHONY: clean-kernel
clean-kernel: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# clean kernel
	time bash -c \
                "unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -c cleanall virtual/kernel"
endif

.PHONY: build-img-%
build-img-%: init
ifeq (1,$(BUILD_IN_DOCKER))
	$(DOCKER_CMD) make $@
else
	@# build image and bootloader together (when the target uses one), in
	@# a single bitbake run, so both stay 'reachable' and neither's
	@# deploy artifacts get pruned by bitbake's sstate reachable-stamps
	@# cleanup
	time bash -c \
		"unset ga_auto_remove GA_AUTO_REMOVE; source ./poky/oe-init-build-env $(BUILD_DIR); bitbake -k $($*) $(if $(filter 1,$(BUILD_BOOTLOADER)),virtual/bootloader)"
	@echo ""
	@echo ""
	@echo "$*" image files should be found here:
	@ls $(IMGS_DIR)/$($*)*
ifeq (1,$(BUILD_BOOTLOADER))
	@echo "u-boot files should be found here:"
	@ls $(IMGS_DIR)/u-boot*
endif
endif

.PHONY: clean-img-%
clean-img-%:
	@# keep only the last one
	@# don't match the symlink or the last build image
	rm -f $(shell find $(IMGS_DIR)/ -name '$($*)-$(TARGET_IMG)*' -type f  \
		! -name $(shell readlink $(IMGS_DIR)/$($*)-$(TARGET_IMG).rootfs.tar.gz) \
		! -name $(shell readlink $(IMGS_DIR)/$($*)-$(TARGET_IMG).rootfs.manifest) \
                )
