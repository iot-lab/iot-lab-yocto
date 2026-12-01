DESCRIPTION = "Pure-Python universal errors-and-erasures Reed-Solomon codec"
HOMEPAGE = "https://github.com/tomerfiliba-org/reedsolomon"
SECTION = "devel/python"
LICENSE = "Unlicense | MIT-0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=ffde61aeb8917e70e0257e0a4b6d103c"

SRC_URI[sha256sum] = "c1359f02742751afe0f1c0de9f0772cc113835aa2855d2db420ea24393c87732"

PYPI_PACKAGE = "reedsolo"

# pure Python: the Cython module is only built with --cythonize
inherit pypi setuptools3

BBCLASSEXTEND = "native"
