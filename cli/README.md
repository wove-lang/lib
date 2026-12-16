<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Command-line parsing

Import `lib:cli/argv`. Call `parse_argv` with argument bytes, an array of
half-open `ArgSpan` ranges excluding the executable, name bytes, `ArgSpec`
rows and mutable `ArgValue` storage with one row per spec. Names omit dashes.

Use `ArgSpecForm:Flag` for booleans (`--flag` or `--no-flag`), `Value`
for `--name=value` or `--name value`, and `Positional` in row order.
`--` ends option recognition. `ArgKind` selects Boolean, SignedInteger (i32),
UnsignedInteger (u32) or Text. Use the original byte ranges for text.
Only consume values on `ArgParseError:None`. Match each row’s `operand` on Absent, Boolean, SignedInteger, UnsignedInteger
or Text. Zero, false and empty text all count as supplied. Failure retains argument and spec indices where applicable.
