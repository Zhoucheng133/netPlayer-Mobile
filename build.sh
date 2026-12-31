#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
version=$(awk '/^version:/ {print $2; exit}' pubspec.yaml | cut -d+ -f1 | tr -d "\"'")
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.-]+)?$ ]]; then
  echo "无法从 pubspec.yaml 读取有效版本号" >&2
  exit 1
fi

flutter build apk --release --split-per-abi --build-number=5

source_dir="build/app/outputs/flutter-apk"
output_dir="build/releases/v$version"
abis=(armeabi-v7a arm64-v8a x86_64)
for abi in "${abis[@]}"; do
  if [[ ! -s "$source_dir/app-$abi-release.apk" ]]; then
    echo "缺少 $abi 的 APK" >&2
    exit 1
  fi
done

mkdir -p "$output_dir"
for abi in "${abis[@]}"; do
  cp "$source_dir/app-$abi-release.apk" "$output_dir/netPlayer-v$version-$abi.apk"
done
echo "APK 已保存到 $PWD/$output_dir"
