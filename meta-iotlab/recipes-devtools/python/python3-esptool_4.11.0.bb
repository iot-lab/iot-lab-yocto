DESCRIPTION = "Serial bootloader utility of the Espressif SoCs (esptool.py)"
HOMEPAGE = "https://github.com/espressif/esptool"
SECTION = "devel/python"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://LICENSE;md5=b234ee4d69f5fce4486a80fdaf4a4263"

SRC_URI[sha256sum] = "496571e4f6e36f7dc9a730dd485c4a9d522c9e7d6bb90ea2fec0a049275fbfad"

PYPI_PACKAGE = "esptool"

inherit pypi python_setuptools_build_meta

# requires_dist of esptool 4.11.0
RDEPENDS:${PN} += " \
    python3-argcomplete \
    python3-bitstring \
    python3-cryptography \
    python3-ecdsa \
    python3-intelhex \
    python3-pyserial \
    python3-pyyaml \
    python3-reedsolo \
"
