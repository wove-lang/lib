#!/bin/sh
# Copyright (c) 2026 wove contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

set -eu

# Select the matching native compiler archive.
case "$(uname -s)-$(uname -m)" in
	Darwin-arm64) platform=macos-arm64 ;;
	Linux-x86_64) platform=linux-x86_64 ;;
	Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
	*) echo "No Wove nightly for $(uname -s)-$(uname -m)" >&2; exit 1 ;;
esac

mkdir -p build
cd build
stage=$(mktemp -d nightly.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
base=https://github.com/wove-lang/wove/releases/download/nightly
archive=wovec-$platform.tar.gz

# Reject mixed downloads if the rolling release changes during installation.
(
	cd "$stage"
	# Fetch the published checksums before either payload.
	for file in SHA256SUMS provenance.json "$archive"; do
		curl -fsSL "$base/$file" -o "$file"
	done
	grep -F "  $archive" SHA256SUMS > selected.sha256
	grep -F '  provenance.json' SHA256SUMS >> selected.sha256
	shasum -a 256 -c selected.sha256
	curl -fsSL "$base/SHA256SUMS" -o SHA256SUMS.again
	cmp SHA256SUMS SHA256SUMS.again
	tar -xzf "$archive" wovec
	./wovec --version
)
mv -f "$stage/wovec" wovec
