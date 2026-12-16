#!/bin/bash

# 修改默认IP
# sed -i 's/192.168.1.1/10.0.0.1/g' package/base-files/files/bin/config_generate

# 更改默认 Shell 为 zsh
# sed -i 's/\/bin\/ash/\/usr\/bin\/zsh/g' package/base-files/files/etc/passwd

# TTYD 免登录
# sed -i 's|/bin/login|/bin/login -f root|g' feeds/packages/utils/ttyd/files/ttyd.config

# 移除要替换的包
if [[ ${HONK_PROFILE:-false} != true ]]; then
  rm -rf feeds/packages/net/mosdns feeds/packages/net/smartdns
  rm -rf feeds/luci/applications/luci-app-mosdns
  rm -rf feeds/luci/themes/luci-theme-argon
fi
rm -rf feeds/packages/net/msd_lite
rm -rf feeds/luci/themes/luci-theme-netgear
rm -rf feeds/luci/applications/luci-app-netdata
rm -rf feeds/luci/applications/luci-app-serverchan

# Git稀疏克隆，只克隆指定目录到本地
git_sparse_clone() (
  local branch="$1" repourl="$2" repodir
  shift 2
  repodir=$(mktemp -d) || exit 1
  trap 'rm -rf "$repodir"' EXIT
  git clone --depth=1 -b "$branch" --single-branch --filter=blob:none --sparse "$repourl" "$repodir" || exit 1
  cd "$repodir" || exit 1
  git sparse-checkout set "$@" || exit 1
  mv -f "$@" "$OLDPWD/package/"
)

# 添加额外插件
git clone --depth=1 -b openwrt-18.06 https://github.com/tty228/luci-app-wechatpush package/luci-app-serverchan
git clone --depth=1 https://github.com/esirplayground/luci-app-poweroff package/luci-app-poweroff
git clone --depth=1 https://github.com/destan19/OpenAppFilter package/OpenAppFilter
git_sparse_clone openwrt-18.06 https://github.com/immortalwrt/luci applications/luci-app-eqos
# git_sparse_clone master https://github.com/syb999/openwrt-19.07.1 package/network/services/msd_lite

# 树莓派 3 从 feeds 安装 Honk 和 OpenClash，跳过 Netdata、其他代理和 DNS 插件。
if [[ ${HONK_PROFILE:-false} == true ]]; then
  git_sparse_clone main https://github.com/Lienol/openwrt-package luci-app-filebrowser
else
  git clone --depth=1 https://github.com/Jason6111/luci-app-netdata package/luci-app-netdata
  git clone --depth=1 https://github.com/kongfl888/luci-app-adguardhome package/luci-app-adguardhome
  git clone --depth=1 https://github.com/ilxp/luci-app-ikoolproxy package/luci-app-ikoolproxy
  git_sparse_clone main https://github.com/Lienol/openwrt-package luci-app-filebrowser luci-app-ssr-mudb-server
  git clone --depth=1 -b main https://github.com/fw876/helloworld package/luci-app-ssr-plus
  git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall-packages package/openwrt-passwall
  git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall package/luci-app-passwall
  git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall2 package/luci-app-passwall2
  git_sparse_clone master https://github.com/vernesong/OpenClash luci-app-openclash
  # SmartDNS
  git clone --depth=1 -b lede https://github.com/pymumu/luci-app-smartdns package/luci-app-smartdns
  git clone --depth=1 https://github.com/pymumu/openwrt-smartdns package/smartdns
  # MosDNS
  git clone --depth=1 https://github.com/sbwml/luci-app-mosdns package/luci-app-mosdns
fi

# Themes
git clone --depth=1 -b 18.06 https://github.com/kiddin9/luci-theme-edge package/luci-theme-edge
# 树莓派 3 使用 LEDE 的 ucode 主题和配套配置页面。
if [[ ${HONK_PROFILE:-false} != true ]]; then
  git clone --depth=1 -b 18.06 https://github.com/jerrykuku/luci-theme-argon package/luci-theme-argon
  git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config package/luci-app-argon-config
fi
git clone --depth=1 https://github.com/xiaoqingfengATGH/luci-theme-infinityfreedom package/luci-theme-infinityfreedom
git_sparse_clone main https://github.com/haiibo/packages luci-theme-atmaterial luci-theme-opentomcat luci-theme-netgear

# 更改 Argon 主题背景
# cp -f $GITHUB_WORKSPACE/images/bg1.jpg package/luci-theme-argon/htdocs/luci-static/argon/img/bg1.jpg

# 晶晨宝盒
git_sparse_clone main https://github.com/ophub/luci-app-amlogic luci-app-amlogic
sed -i "s|firmware_repo.*|firmware_repo 'https://github.com/haiibo/OpenWrt'|g" package/luci-app-amlogic/root/etc/config/amlogic
# sed -i "s|kernel_path.*|kernel_path 'https://github.com/ophub/kernel'|g" package/luci-app-amlogic/root/etc/config/amlogic
sed -i "s|ARMv8|ARMv8_PLUS|g" package/luci-app-amlogic/root/etc/config/amlogic

# msd_lite
git clone --depth=1 https://github.com/ximiTech/luci-app-msd_lite package/luci-app-msd_lite
git clone --depth=1 https://github.com/ximiTech/msd_lite package/msd_lite

# Alist
# git clone --depth=1 https://github.com/sbwml/luci-app-alist package/luci-app-alist

# DDNS.to
git_sparse_clone main https://github.com/linkease/nas-packages-luci luci/luci-app-ddnsto
git_sparse_clone master https://github.com/linkease/nas-packages network/services/ddnsto

# 使用独立 iStore feed 时，避免重复注册同名软件包。
if [[ ! -f feeds/istore/luci/luci-app-store/Makefile ]]; then
  git_sparse_clone main https://github.com/linkease/istore-ui app-store-ui
  git_sparse_clone main https://github.com/linkease/istore luci
fi

# 在线用户页面依赖 nlbwmon，树莓派 3 不安装这两个插件。
if [[ ${HONK_PROFILE:-false} != true ]]; then
  git_sparse_clone main https://github.com/haiibo/packages luci-app-onliner
  sed -i '$i uci set nlbwmon.@nlbwmon[0].refresh_interval=2s' package/lean/default-settings/files/zzz-default-settings
  sed -i '$i uci commit nlbwmon' package/lean/default-settings/files/zzz-default-settings
  chmod 755 package/luci-app-onliner/root/usr/share/onliner/setnlbw.sh
fi

# x86 型号只显示 CPU 型号
sed -i 's/${g}.*/${a}${b}${c}${d}${e}${f}${hydrid}/g' package/lean/autocore/files/x86/autocore

# 修改本地时间格式
sed -i 's/os.date()/os.date("%a %Y-%m-%d %H:%M:%S")/g' package/lean/autocore/files/*/index.htm

# 修改版本为编译日期
date_version=$(date +"%y.%m.%d")
orig_version=$(cat "package/lean/default-settings/files/zzz-default-settings" | grep DISTRIB_REVISION= | awk -F "'" '{print $2}')
sed -i "s/${orig_version}/R${date_version} by go-laoji/g" package/lean/default-settings/files/zzz-default-settings

# 新版 hostapd 已在 CONFIG_MBO 中设置 NEED_GAS。
if [[ ${LEGACY_HOSTAPD_PATCH:-true} == true ]]; then
  cp -f "$GITHUB_WORKSPACE/scripts/011-fix-mbo-modules-build.patch" package/network/services/hostapd/patches/
fi

# 修复 armv8 设备 xfsprogs 报错
sed -i 's/TARGET_CFLAGS.*/TARGET_CFLAGS += -DHAVE_MAP_SYNC -D_LARGEFILE64_SOURCE/g' feeds/packages/utils/xfsprogs/Makefile

# 修改 Makefile
find package/*/ -maxdepth 2 -path "*/Makefile" | xargs -i sed -i 's/..\/..\/luci.mk/$(TOPDIR)\/feeds\/luci\/luci.mk/g' {}
find package/*/ -maxdepth 2 -path "*/Makefile" | xargs -i sed -i 's/..\/..\/lang\/golang\/golang-package.mk/$(TOPDIR)\/feeds\/packages\/lang\/golang\/golang-package.mk/g' {}
find package/*/ -maxdepth 2 -path "*/Makefile" | xargs -i sed -i 's/PKG_SOURCE_URL:=@GHREPO/PKG_SOURCE_URL:=https:\/\/github.com/g' {}
find package/*/ -maxdepth 2 -path "*/Makefile" | xargs -i sed -i 's/PKG_SOURCE_URL:=@GHCODELOAD/PKG_SOURCE_URL:=https:\/\/codeload.github.com/g' {}

# 取消主题默认设置
find package/luci-theme-*/* -type f -name '*luci-theme-*' -print -exec sed -i '/set luci.main.mediaurlbase/d' {} \;

# 调整 V2ray服务器 到 VPN 菜单
# sed -i 's/services/vpn/g' feeds/luci/applications/luci-app-v2ray-server/luasrc/controller/*.lua
# sed -i 's/services/vpn/g' feeds/luci/applications/luci-app-v2ray-server/luasrc/model/cbi/v2ray_server/*.lua
# sed -i 's/services/vpn/g' feeds/luci/applications/luci-app-v2ray-server/luasrc/view/v2ray_server/*.htm

if [[ ${FEEDS_INDEX_ONLY:-false} == true ]]; then
  ./scripts/feeds update -a -i || exit 1
else
  ./scripts/feeds update -a
fi
./scripts/feeds install -a
