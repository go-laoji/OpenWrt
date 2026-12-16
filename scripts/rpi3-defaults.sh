#!/bin/sh

# An upstream router serves this LAN. Keep dnsmasq available for local DNS.
if [ "$(uci -q get network.lan.proto)" = dhcp ]; then
	uci -q batch <<'UCI'
set dhcp.lan.ignore='1'
set dhcp.lan.dhcpv4='disabled'
set dhcp.lan.dhcpv6='disabled'
set dhcp.lan.ra='disabled'
set dhcp.lan.ndp='disabled'
commit dhcp
UCI
fi

# The legacy Lua-only Argon release cannot supply LuCI 25.12's templates.
theme=argon
for template in header footer sysauth header_login out_header_login footer_login; do
	[ -s "/usr/share/ucode/luci/template/themes/argon/$template.ut" ] || theme=bootstrap
done
[ -s /www/luci-static/resources/menu-argon.js ] || theme=bootstrap
uci set luci.main.mediaurlbase="/luci-static/$theme"
uci commit luci
