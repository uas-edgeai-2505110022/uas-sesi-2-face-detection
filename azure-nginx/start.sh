#!/bin/sh
set -eu
umask 077
test "$(id -u)" != 0
test -r /run/uas/.htpasswd
token=$(sed -n 's/^EDGE_TOKEN=//p' /run/uas/.env)
case "$token" in
    ''|*[!0-9a-f]*) echo "Invalid EDGE_TOKEN" >&2; exit 1 ;;
esac
test "${#token}" -eq 64
printf 'proxy_set_header Authorization "";\nproxy_set_header X-Edge-Token "%s";\n' "$token" > /tmp/edge.inc
unset token
nginx -t
exec nginx -g 'daemon off;'
