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
