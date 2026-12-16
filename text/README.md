<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Text

## UTF-8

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

## Quoted strings

Import `lib:text/escape`. Pass valid UTF-8 and the opening quote offset to
`scan_double_quoted`. Set `allow_nul` for the extra `\0` escape. Pass a
successful span to `validate_double_quoted_scalars` or `decode_double_quoted`.
A short destination retains complete scalars. Error spans use byte offsets.

`write_quoted` takes a mutable buffer, a cursor from `lib:bytes/writer` and
the input bytes. It rejects invalid UTF-8 before writing and escapes ASCII
controls as lowercase Unicode escapes. A short buffer retains the prefix.
