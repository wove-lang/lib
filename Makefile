# Copyright (c) 2026 wove contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

.PHONY: test nightly

test: build/wovec
	build/wovec test base/base10/base10.wove
	build/wovec test base/base10/wide128/wide128.wove
	@result=$$(build/wovec test base/base10/wide256/wide256.wove --cflag=-std=c23 2>&1) && { printf '%s\n' "$$result"; } || { \
		printf '%s\n' "$$result" >&2; \
		test "$$(printf '%s\n' "$$result" | wc -l)" -eq 1 && \
		printf '%s\n' "$$result" | grep -q '^{"code":89,"message":"i256 and u256 require working C23 _BitInt(256) support",' || exit 1; \
		echo "Skipping wide256 on this target"; \
	}
	build/wovec test base/base16/base16.wove
	build/wovec test base/base62/base62.wove
	build/wovec test bytes/bytes.wove
	build/wovec test bytes/packed/packed.wove
	build/wovec test bytes/writer/writer.wove
	build/wovec test cli/argv/argv.wove
	build/wovec test collections/capacity/capacity.wove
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
	build/wovec test text/width/width.wove
	build/wovec test text/escape/escape.wove
	build/wovec test io/write/write.wove
	build/wovec test io/process/process.wove
	build/wovec test io/temp/temp.wove
	build/wovec test json/json.wove
	build/wovec test math/uint128/uint128.wove
	build/wovec test path/posix/posix.wove
	build/wovec test worker/worker.wove --cflag=-pthread
	build/wovec test worker/thread/thread.wove --cflag=-pthread
	build/wovec test worker/queue/queue.wove --cflag=-pthread
	build/wovec test worker/transfer/transfer.wove --cflag=-pthread
	build/wovec test worker/pool/service.wove --cflag=-pthread
	build/wovec test worker/pool/team.wove --cflag=-pthread
	build/wovec test worker/pool/single.wove --cflag=-pthread
	build/wovec test worker/pool/receipt.wove --cflag=-pthread
	build/wovec test worker/pool/completion.wove --cflag=-pthread
	build/wovec test worker/pool/scalar.wove --cflag=-pthread
	build/wovec test worker/pool/batch.wove --cflag=-pthread
	build/wovec test worker/pool/maps.wove --cflag=-pthread
	build/wovec test worker/pool/pool.wove --cflag=-pthread

nightly build/wovec:
	sh .github/tools/nightly.sh
