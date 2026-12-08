#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/miremote-test.XXXXXXXX")"
printf '测试目录：%s\n' "$scratch"
"$root/scripts/build-app.sh" "$scratch/MiRemote.app"
exe="$scratch/MiRemote.app/Contents/MacOS/MiRemoteButtons"
"$exe" --callout-self-test
"$exe" --status-icon-self-test
"$exe" --voice-meter-self-test
"$exe" --voice-preference-self-test
"$exe" --modifier-self-test
swiftc "$root/Sources/BridgeError.swift" "$root/Sources/ATVVProtocol.swift" "$root/Sources/ADPCMDecoder.swift" "$root/Sources/RemoteBattery.swift" "$root/Tests/main.swift" -o "$scratch/battery-test"
"$scratch/battery-test"
printf '应用构建和自检通过。未运行音频驱动安装或实体设备交互。\n'
