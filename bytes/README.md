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
