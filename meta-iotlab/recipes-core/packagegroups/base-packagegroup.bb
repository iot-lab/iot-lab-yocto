DESCRIPTION = "default package group list for images"
LICENSE = "GPL-2.0-only"

inherit packagegroup

RDEPENDS:${PN} += " \
    avarice \
    avrdude \
    base-files \
    base-config \
    initrdscripts-settime \
    initrdscripts-volatile \
    openocd \
    openocd-legacy \
    openocd-ti \
    python3-pyserial        \
    python3-intelhex        \
    python3-cc2538-bsl \
    python3-pyocd \
    edbg \
    pycom-utils \
    "

# No Segger J-Link software: not redistributable, it is added to the gateway
# images when they are deployed on a site (iot-lab-install, upload_yocto)
