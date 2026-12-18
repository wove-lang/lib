<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Wove library

- [base](base/README.md) reads and writes decimal integers and encodes and decodes Base16 and Base62.
- [bytes](bytes/README.md) compares, searches and copies byte views.
- [cli](cli/README.md) parses typed command-line options and positional arguments.
- [collections](collections/README.md) provides in-place sorting, hash maps, sets, record indexes and membership filters.
- [hashing](hashing/README.md) provides FNV-1a, BLAKE2b-256, SHA-1 and SHA-256 through a shared `Hasher` trait.
- [io](io/README.md) provides POSIX I/O.
- [json](json/README.md) parses JSON and JSONC and writes compact JSON.
- [math](math/README.md) provides portable unsigned 128-bit arithmetic.
- [path](path/README.md) joins and normalizes POSIX byte paths.
- [test](test/README.md) provides assertions for inline Wove tests.
- [text](text/README.md) handles UTF-8, display columns and quoted strings.
- [worker](worker/README.md) runs checked operations on POSIX threads and reusable pools.
