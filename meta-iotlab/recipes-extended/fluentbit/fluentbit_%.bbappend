# Fluent Bit for the streaming of the measures by the gateway: one process
# per streaming experiment, started by gateway_code (no service at boot with
# sysvinit). Inputs, filters and outputs used: tcp, parser, rewrite_tag,
# modify, influxdb over TLS.

# Not used by the gateway: AWS, Calyptia, Go plugins, YAML configuration,
# SQLite (as in the gateway root filesystem image of iot-lab-gateway).
# signv4 stays: without it 3.2.8 doesn't build (flb_http_client.c gets the
# upstream HA declarations through flb_signv4_ng.h).
PACKAGECONFIG:remove = "aws custom-calyptia proxy-go config-yaml sqldb"

# gateway_code runs /usr/local/bin/fluent-bit (path of the gateway root
# filesystem image)
do_install:append() {
    install -d ${D}/usr/local/bin
    ln -sf ../../bin/fluent-bit ${D}/usr/local/bin/fluent-bit
}

FILES:${PN} += "/usr/local/bin/fluent-bit"
