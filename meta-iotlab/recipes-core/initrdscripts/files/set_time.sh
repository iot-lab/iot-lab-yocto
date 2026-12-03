#! /bin/sh

DESC="Clock set at boot (chrony)"
NAME=set_time.sh

set -x

# Clock set once from the default gateway (no real time clock), before the
# chronyd service: chronyd -q steps the clock and exits
date
timeout 30 /usr/sbin/chronyd -q 'server networkgateway iburst'
date
