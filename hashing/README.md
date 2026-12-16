<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Hashing

Set `"paths": {"lib": "vendor/wove-lib"}` in your project's `wovec.jsonc`,
adjusting the path to this checkout.

| Directory import | State | Whole input | Digest |
| --- | --- | --- | --- |
| `lib:hashing/fnv1a` | `Fnv1a` | `fnv1a_digest` | `u32` |
| `lib:hashing/blake2b` | `Blake2b` | `blake2b_digest` | `[]u8{32}` |
| `lib:hashing/sha1` | `Sha1` | `sha1_digest` | `[]u8{20}` |
| `lib:hashing/sha256` | `Sha256` | `sha256_digest` | `[]u8{32}` |

## Whole input

Import the digest function and pass a byte view or string literal.

```lisp
(use wove-lib "lib:hashing/blake2b" (only blake2b_digest))

(fn example (params) (returns []u8{32})
	(body (return (call blake2b_digest "abc"))))
```

BLAKE2b uses the unkeyed, sequential 32-byte parameterization from
[RFC 7693](https://www.rfc-editor.org/rfc/rfc7693). The digest size is part
of initialization. Truncating a BLAKE2b-512 digest gives a different result.
SHA-1 and SHA-256 use [FIPS 180-4](https://csrc.nist.gov/pubs/fips/180-4/upd1/final)
byte order and accept messages shorter than 2^64 bits. Use SHA-1 for legacy
compatibility only. All three return raw bytes. Apply any text encoding separately.

## Incremental input

Each algorithm exposes a constructor, an update function and a finish
function. Wove scopes implementations to their declaring module. To use
method syntax in your module, import the trait and bind the functions locally.

```lisp
(use wove-lib "lib:hashing/hasher" (only (type Hasher)))
(use wove-lib "lib:hashing/blake2b"
	(only (type Blake2b) blake2b blake2b_update blake2b_finish))

(impl Hasher Blake2b
	(type Digest []u8{32})
	(fn init blake2b)
	(fn update blake2b_update)
	(fn finish blake2b_finish))

(fn example (params) (returns []u8{32})
	(body
		(let-mut hash (Blake2b:init))
		(hash.update "a")
		(hash.update "bc")
		(return hash.finish)))
```

Both examples hash the same three bytes. Each update appends exactly its
input. An empty update preserves the state. Finish takes a copy, so you can
read the same digest again or continue updating. For the other algorithms,
use the state and digest type in the table and the corresponding function
prefix, such as `sha256`, `sha256_update` and `sha256_finish`.

## FNV-1a helpers

The 32-bit FNV-1a implementation also supports byte, span and word updates.

```lisp
(use wove-lib "lib:hashing/fnv1a"
	(only (value fnv1a_seed) fnv1a_byte fnv1a_span fnv1a_u32_le))
```

Start with `fnv1a_seed` and pass each returned hash to the next call.
`fnv1a_span` takes a start index and an exclusive end index.
`fnv1a_u32_le` hashes all four bytes in little-endian order.
