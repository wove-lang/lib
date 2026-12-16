# Copyright (c) 2026 wove contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

.PHONY: test nightly

test: build/wovec
	build/wovec test hashing/fnv1a/fnv1a.wove

nightly build/wovec:
	sh .github/tools/nightly.sh
