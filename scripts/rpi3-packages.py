"""Merge the Raspberry Pi 3 profile and check the selected and installed packages."""

import argparse
import re
from pathlib import Path

# Keep v2ray-geoip and v2ray-geosite (Honk's data), but no other proxy cores.
EXCLUDED_PACKAGES = re.compile(
    r"^(?:(?:luci-app|luci-i18n)-)?(?:airplay2|shairport-sync|netdata|"
    r"adguardhome|ikoolproxy|mosdns|smartdns|"
    r"passwall2?|ssr|vssr|shadowsocksr?|xray|v2ray-(?:core|plugin)|sing-box|"
    r"mihomo|clash|nikki|homeproxy|daed?|trojan|naiveproxy|hysteria2?|tuic)"
    r"(?:$|[-_])", re.IGNORECASE
)


def disabled_packages(profile):
    return set(re.findall(r"^# CONFIG_PACKAGE_(\S+) is not set$", profile, re.M))


def merge(profile, shared):
    # Board options override shared settings, including the suboptions of disabled apps.
    keys = set(re.findall(r"^(?:# )?(CONFIG_[^ =\n]+)", profile, re.M))
    prefixes = tuple("CONFIG_PACKAGE_" + pkg + "_" for pkg in disabled_packages(profile))
    lines = [profile.rstrip()]
    for line in shared.splitlines():
        key = line.removeprefix("# ").split("=", 1)[0].split(" ", 1)[0]
        if key not in keys and not key.startswith(prefixes):
            lines.append(line)
    return "\n".join(lines) + "\n"


def check(packages, required, profile):
    missing = set(required) - packages
    # Kconfig selects can override an explicit "is not set" in the board profile.
    disabled = disabled_packages(profile)
    unexpected = sorted(pkg for pkg in packages if pkg in disabled or EXCLUDED_PACKAGES.match(pkg))
    if missing:
        raise SystemExit("Missing packages: " + ", ".join(sorted(missing)))
    if unexpected:
        raise SystemExit("Unexpected Raspberry Pi 3 packages: " + ", ".join(unexpected))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("merge", "config", "manifest"))
    parser.add_argument("path", type=Path)
    parser.add_argument("value", help="shared configuration file or space-separated required packages")
    parser.add_argument("--profile", type=Path, default=Path(__file__).resolve().parents[1] / "configs/rpi3.config")
    args = parser.parse_args()
    content = args.path.read_text()
    if args.mode == "merge":
        print(merge(content, Path(args.value).read_text()), end="")
    elif args.mode == "config":
        check(set(re.findall(r"^CONFIG_PACKAGE_(\S+)=y$", content, re.M)), args.value.split(), args.profile.read_text())
    else:
        check({line.split()[0] for line in content.splitlines() if line.strip()}, args.value.split(), args.profile.read_text())
