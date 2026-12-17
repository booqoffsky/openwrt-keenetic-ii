# SPDX-License-Identifier: GPL-2.0-only

define Device/zyxel_keenetic-giga-ii
  SOC := rt6855a
  IMAGE_SIZE := 14976k
  DEVICE_VENDOR := Zyxel
  DEVICE_MODEL := Keenetic Giga II
  IMAGES += factory.bin
  IMAGE/factory.bin := $$(sysupgrade_bin) | pad-to $$$$(BLOCKSIZE) | \
	check-size | \
	zyimage -d 0x6215 -v "ZyXEL Keenetic Giga II"
  DEVICE_PACKAGES := kmod-rt2800-pci kmod-switch-rtl8367b \
	kmod-usb2 kmod-usb-ohci kmod-usb-storage \
	kmod-usb-ledtrig-usbport \
	rt2800-pci-firmware
endef
TARGET_DEVICES += zyxel_keenetic-giga-ii

# NDMS U-Boot jumps to ih_ep after decompressing the kernel. Kernel/CopyImage
# puts .elf before the optional per-device rootfs suffix of the input file.
# Resolve the entry at recipe expansion time, when the matching ELF exists.
define Build/keenetic-ii-uImage
	$(foreach KERNEL_ENTRY,$(or $(shell \
		LC_ALL=C $(KERNEL_CROSS)readelf -h "$(basename $<).elf$(suffix $<)" | \
		awk '/Entry point address:/ && $$NF ~ /^0x[[:xdigit:]]+$$/ { print $$NF; exit }'), \
		$(error Cannot determine the kernel entry point for $<)), \
		$(call Build/uImage,$(1)))
endef

# Additional packages for the Rich image variant, on top of the minimal
# base profile: USB mass storage with UAS and filesystems, and a full
# wpad (the base default wpad-basic-mbedtls has WPS compiled out).
KEENETIC_II_RICH_PACKAGES := kmod-usb-storage-uas \
	kmod-fs-vfat kmod-fs-ext4 kmod-nls-cp437 kmod-nls-utf8 \
	block-mount dosfstools \
	-wpad-basic-mbedtls wpad

KEENETIC_II_EXTRA_PACKAGES := luci kmod-zram zram-swap kmod-nft-queue \
	curl gzip coreutils coreutils-sort coreutils-sleep \
	libnetfilter-queue1 libcap unzip

define Device/zyxel_keenetic-ii
  SOC := rt6855a
  IMAGE_SIZE := 14976k
  DEVICE_VENDOR := Zyxel
  DEVICE_MODEL := Keenetic II
  KERNEL := $(KERNEL_DTB) | keenetic-ii-uImage lzma
  IMAGES += factory.bin
  IMAGE/factory.bin := $$(sysupgrade_bin) | pad-to $$$$(BLOCKSIZE) | \
	check-size | \
	zyimage -d 0x5215 -v "ZyXEL Keenetic II"
  DEVICE_PACKAGES := kmod-rt2800-pci \
	kmod-usb2 kmod-usb-ohci kmod-usb-storage \
	kmod-usb-ledtrig-usbport \
	rt2800-pci-firmware
endef
TARGET_DEVICES += zyxel_keenetic-ii

# The target has no package repository, so the rich profile ships the
# extra packages in the image, including LuCI, which the base profile
# omits as upstream device profiles do. The rich image runs on the same
# board as the base profile, which sysupgrade verifies against
# SUPPORTED_DEVICES.
define Device/zyxel_keenetic-ii-rich
  $(Device/zyxel_keenetic-ii)
  DEVICE_DTS := rt6855a_zyxel_keenetic-ii
  DEVICE_MODEL := Keenetic II (Rich)
  SUPPORTED_DEVICES := zyxel,keenetic-ii
  DEVICE_PACKAGES += $(KEENETIC_II_RICH_PACKAGES) $(KEENETIC_II_EXTRA_PACKAGES)
endef
TARGET_DEVICES += zyxel_keenetic-ii-rich
