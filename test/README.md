<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Test assertions

Set `"paths": {"lib": "vendor/wove-lib"}` in your project's `wovec.jsonc`,
adjusting the path to this checkout.

Import `assert` inside a test-only group. Pass the condition and a
message. On failure, `assert` prints the message to stderr with a
newline and exits the current test with status 1. The runner reports the
test name and continues with the remaining tests.

```lisp
(group
	(@pragma (cfg test))

	(use wove-lib "lib:test/assert" (only assert))

	(fn addition_preserves_identity (params) (returns void)
		(@pragma (test))
		(body
			(call assert (:eq? (:add 7u32 0u32) 7u32) "Adding zero should preserve the value"))))
```

Use `assert_bytes` to compare two byte views of equal length and content,
including embedded zeroes. For binary vectors, import `assert_hex` from the same directory. It compares
the entire byte view to a lowercase hexadecimal string, including leading zeroes.

```lisp
(let bytes ([]u8{3}:new 0u8 10u8 255u8))
(call assert_hex &bytes "000aff" "Expected three bytes in order")
```

Run `build/wovec test MODULE.wove` to execute a module's tests. In this
repository, `make test` runs the full suite with Clang and downloads the
verified Wove nightly on first use. Run `make nightly` to refresh it.
