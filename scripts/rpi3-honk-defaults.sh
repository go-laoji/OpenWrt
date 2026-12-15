#!/bin/sh
# Keep routed traffic on the eBPF path. Honk uses its upstream first-run setup.
uci -q batch <<'UCI'
set firewall.@defaults[0].flow_offloading='0'
set firewall.@defaults[0].flow_offloading_hw='0'
commit firewall
set openclash.config.enable='0'
set openclash.config.core_version='linux-arm64'
set openclash.config.small_flash_memory='1'
commit openclash
UCI
