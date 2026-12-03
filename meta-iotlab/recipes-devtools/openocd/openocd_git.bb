SUMMARY = "Free and Open On-Chip Debugging, In-System Programming and Boundary-Scan Testing"
DESCRIPTION = "openocd main, /usr/local/bin/openocd: the openocd of the open \
nodes of the gateway code (RP2040, nRF52/nRF53/nRF54L target/nordic scripts). \
Same revisions as the gateway root filesystem image (iot-lab-gateway \
Dockerfile, openocd stage). The m3, a8-m3 and control nodes use openocd-legacy."
HOMEPAGE = "https://openocd.org"
SECTION = "utils"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=599d2d1ee7fc84c0467b3d19801db870"

DEPENDS = "libusb1 libftdi hidapi texinfo-native"

# Internal jimtcl (the revision of the openocd submodule) and libjaylink
# 0.5.0: the USB PIDs of the recent J-Link OB firmwares (0x1025 nRF52840-DK,
# 0x1069 nRF54L15-DK)
SRC_URI = " \
    git://github.com/openocd-org/openocd.git;protocol=https;name=openocd;nobranch=1 \
    git://github.com/msteveb/jimtcl.git;protocol=https;destsuffix=git/jimtcl;name=jimtcl;nobranch=1 \
    git://gitlab.zapb.de/libjaylink/libjaylink.git;protocol=https;destsuffix=git/src/jtag/drivers/libjaylink;name=libjaylink;nobranch=1 \
"

SRCREV_FORMAT = "openocd"
SRCREV_openocd = "5088db4c9154ca833c6d558381074b33672e127a"
SRCREV_jimtcl = "d5243a25c488dfe751ef218828f13516e04ea2ba"
# 0.5.0
SRCREV_libjaylink = "5b9ab7b06249af69d349c3ce8b29e8769845071e"

PV = "0.12.0+git"
S = "${UNPACKDIR}/git"

inherit pkgconfig autotools-brokensep gettext

# /usr/local, the path of the gateway code (gateway_code NodeOpenOCDBase).
# Given to configure after the paths of oe_runconf (the last one wins): the
# prefix variable of the recipe also sets the sysroot paths of pkg-config.
OPENOCD_PREFIX = "/usr/local"

EXTRA_OECONF = " \
    --prefix=${OPENOCD_PREFIX} --exec-prefix=${OPENOCD_PREFIX} \
    --bindir=${OPENOCD_PREFIX}/bin --datadir=${OPENOCD_PREFIX}/share \
    --enable-internal-jimtcl --enable-internal-libjaylink \
    --enable-ftdi --enable-cmsis-dap --enable-hidapi-libusb --enable-jlink \
    --disable-werror --disable-doxygen-html --without-capstone \
"

do_configure() {
    ./bootstrap nosubmodule
    install -m 0755 ${STAGING_DATADIR_NATIVE}/gnu-config/config.guess ${S}/jimtcl/autosetup
    install -m 0755 ${STAGING_DATADIR_NATIVE}/gnu-config/config.sub ${S}/jimtcl/autosetup
    oe_runconf
}

do_install() {
    oe_runmake DESTDIR=${D} install
    rm -rf ${D}${infodir} ${D}${mandir} ${D}${OPENOCD_PREFIX}/share/info ${D}${OPENOCD_PREFIX}/share/man
    # left empty by the documentation paths of oe_runconf
    rmdir --ignore-fail-on-non-empty ${D}${datadir}
}

FILES:${PN} = " \
    ${OPENOCD_PREFIX}/bin/openocd \
    ${OPENOCD_PREFIX}/share/openocd \
"
FILES:${PN}-dbg += "${OPENOCD_PREFIX}/bin/.debug"

# Can't be built with ccache
CCACHE_DISABLE = "1"
