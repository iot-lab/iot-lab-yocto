DESCRIPTION = "Control Node Serial Interface"
LICENSE = "CECILL-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/CECILL-2.0;md5=574109ac4bdff61f9c3e0de892ecbd19"

DEPENDS = "oml2 oml2-native"

SRC_URI  = "git://github.com/iot-lab/control_node_serial.git;protocol=https;branch=main;tag=1.0.0"

PR = "r5"
PV = "1.0.0"

S = "${UNPACKDIR}/git"
# 1.0.0 (the time64 printf fix of the former patch is in it)
SRCREV = "38b0ffd9321a8952d4bbf191a37bf0722f98b814"

do_install() {
	install -d ${D}${bindir}
	install -m 755 ${S}/control_node_serial_interface ${D}${bindir}
}
