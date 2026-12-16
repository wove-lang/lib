<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Hashing

## FNV-1a

Set `"paths": {"lib": "vendor/wove-lib"}` in your project's `wovec.jsonc`,
adjusting the path to this checkout. Import the 32-bit hash operations with

```lisp
(use wove-lib "lib:hashing/fnv1a"
	(only (value fnv1a_seed) fnv1a_byte fnv1a_span fnv1a_u32_le))
```

Start with `fnv1a_seed` and pass each returned hash to the next call.
`fnv1a_span` takes a start index and an exclusive end index.
`fnv1a_u32_le` hashes all four bytes in little-endian order.
