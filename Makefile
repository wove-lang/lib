# Copyright (c) 2026 wove contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

.PHONY: test nightly

test: build/wovec
	build/wovec test base/base16/base16.wove
	build/wovec test base/base62/base62.wove
	build/wovec test bytes/bytes.wove
	build/wovec test collections/sort/sort.wove
	build/wovec test collections/hash_index/hash_index.wove
	build/wovec test collections/byte_keys/byte_keys.wove
	build/wovec test collections/integer_keys/integer_keys.wove
	build/wovec test collections/hash_filter/hash_filter.wove
	build/wovec test collections/hash_set/hash_set.wove
	build/wovec test collections/hash_map/hash_map.wove
	build/wovec test hashing/fnv1a/fnv1a.wove
	build/wovec test hashing/blake2b/blake2b.wove
	build/wovec test hashing/sha1/sha1.wove
	build/wovec test hashing/sha256/sha256.wove
	build/wovec test text/utf8/utf8.wove

nightly build/wovec:
	sh .github/tools/nightly.sh
