#!/bin/sh
# board_detect sources this after bcm27xx/02_network. config_generate keeps
# existing network settings on upgrades and creates br-lan on fresh installs.
. /lib/functions/uci-defaults.sh

case "$(board_name)" in
	raspberrypi,3-model-b|raspberrypi,3-model-b-plus)
		board_config_update
		ucidef_set_interface_lan "eth0" "dhcp"
		board_config_flush
		;;
esac
