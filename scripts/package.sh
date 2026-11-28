#!/bin/zsh
# 构建并打成发布用的 zip：build/Dawn-to-Dusk-<版本>.zip（通用二进制，ad-hoc 签名）。
# 一键安装脚本（daijx-ai/in-the-know 的 install.sh）从 GitHub Release 取这个 zip。
set -euo pipefail
project_root="${0:A:h:h}"
"$project_root/scripts/build.sh" >/dev/null
app="$project_root/build/朝夕.app"
ver="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")"
zip="$project_root/build/Dawn-to-Dusk-$ver.zip"
rm -f "$zip"
/usr/bin/ditto -c -k --keepParent --sequesterRsrc "$app" "$zip"
print -r -- "$zip"
