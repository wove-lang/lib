<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# UTF-8

Import `lib:text/utf8`. Use `utf8_invalid_offset` for the optional byte
offset of the first malformed scalar or `has_invalid_utf8` for a boolean.
Truncation and invalid continuations report the original lead position.

`utf8_width` classifies a lead byte. `valid_utf8_width source cursor lead`
checks the complete sequence at the given position and returns zero on
failure. `copy_utf8_scalar` copies an already validated scalar into reserved
output space.

Use `utf8_scalar_width` to measure a Unicode scalar (zero for invalid input).
`utf8_encode (&mut output) start scalar` returns the optional next byte
offset and leaves the buffer intact on failure. `utf8_decode source start`
returns the optional scalar, including U+0000.
