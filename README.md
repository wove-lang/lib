<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Wove library

Run `make test` with Clang installed. The first run downloads and verifies
the Wove nightly in `build/wovec`. Run `make nightly` to refresh it.

## FNV-1a

Set `"paths": {"lib": "vendor/wove-lib"}` in your project's `wovec.jsonc`,
adjusting the path to this checkout. Import the 32-bit hash operations with

```lisp
(use wove-lib "lib:hashing/fnv1a.wove"
	(only (value fnv1a_seed) fnv1a_byte fnv1a_span fnv1a_u32_le))
```

Start with `fnv1a_seed` and pass each returned hash to the next call.
`fnv1a_span` takes a start index and an exclusive end index.
`fnv1a_u32_le` hashes all four bytes in little-endian order.

## Test assertions

Import `assert` inside a test-only group. Pass the condition and a
borrowed message. On failure, `assert` prints the message to stderr with a
newline and exits the current test with status 1. The runner reports the
test name and continues with the remaining tests.

```lisp
(group
	(@pragma (cfg test))

	(use wove-lib "lib:test/assert.wove" (only assert))

	(let empty "")
	(let seed_error "An empty input should preserve the seed")

	(fn empty_input_preserves_seed (params) (returns void)
		(@pragma (test))
		(body
			(call assert (:eq? (call fnv1a_span fnv1a_seed &empty 0u32 0u32) fnv1a_seed) &seed_error))))
```
