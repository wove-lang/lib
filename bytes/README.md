<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Byte views

```lisp
(use wove-lib "lib:bytes" (only bytes_compare bytes_equal bytes_equal_span bytes_starts_with bytes_ends_with))
```

All operations borrow their inputs. Embedded zeroes are ordinary bytes.

- `bytes_equal` compares complete views.
- `bytes_equal_span left start end right other_start other_end` compares
  half-open spans. Supply offsets within each view. Different lengths
  and empty spans need no byte reads.
- `bytes_compare` returns -1, 0 or 1 in unsigned lexicographic order.
  A proper prefix sorts first.
- `bytes_starts_with` and `bytes_ends_with` accept an empty prefix or suffix.
- `bytes_find source needle start` returns the optional first offset of a
  nonempty match at or after start.
- `bytes_copy source (&mut destination) offset` writes into reserved space
  and returns the end offset. Supply room for the entire input.
- `is_byte_at` and `is_three_bytes` match fixed bytes in checked ranges.

## Bounded writing

Import `lib:bytes/writer`. Start with `(call written_offset 0u32)` and
pass the returned `ByteWriter` to each subsequent operation. `write_byte`
and `write_bytes` append only complete fragments. `write_prefix` retains
the fitting part on overflow. `advance_write` measures without a buffer.
Match the result for `Written` (next offset), `OutputCapacity` or
`InvalidUtf8`. The latter can come from quoted text emission.

## Packed arguments

Import `lib:bytes/packed`. Each argument ends in NUL, including empty
arguments. `argument_end` returns the next terminator or the end of the view.
`list_matches` tests exact or prefix membership. Validate argv[0] with
`valid_program`. Pass the successful `count_arguments` result for the same
input to `argument_vector`. The count includes argv[0] and the returned
rows each own their bytes.
