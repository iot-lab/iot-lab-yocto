# Fluent Bit for the streaming of the measures by the gateway: one process
# per streaming experiment, started by gateway_code (no service at boot with
# sysvinit). Inputs, filters and outputs used: tcp, parser, rewrite_tag,
# modify, influxdb over TLS.

# The PACKAGECONFIG of meta-oe is kept: 3.2.8 doesn't build with some of
# its plugins removed (flb_http_client.c then misses the upstream HA
# declarations, even with signv4 kept).

# gateway_code runs /usr/local/bin/fluent-bit (path of the gateway root
# filesystem image)
do_install:append() {
    install -d ${D}/usr/local/bin
    ln -sf ../../bin/fluent-bit ${D}/usr/local/bin/fluent-bit
}

FILES:${PN} += "/usr/local/bin/fluent-bit"
