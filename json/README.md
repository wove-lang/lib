<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# JSON

Import `lib:json`. Supply a mutable slice of `JsonNode` with one slot per
value, including containers. `allocate_json_workspace` can size this for
you. Always check the parse result before reading the rows.

```wove
(use wove-lib "lib:json" (only (type JsonNode) json_parse))

(let-mut nodes ([]JsonNode:alloc 3u32))
(let parsed (call json_parse "[1,true]" (&mut nodes)))
```

- `json_parse` reads one JSON value with no comments or trailing commas.
- `jsonc_parse` permits line and block comments.
- `jsonc_parse_with_options` additionally accepts a trailing comma when
  its final argument is true.
- `json_frame` finds a candidate value in a stream. Parse that span to
  validate its structure.

On success `error` is `JsonError:None`. Row zero is the root. Follow `first_child`
and `next_sibling` until -1, using `key_known` to identify object members.
Keep the input alive for the half-open byte spans. Numbers retain their
original spelling. Use `json_decode_string` for quoted keys and values.
On failure discard the rows and use the error span in the original input.

The declaration order of `JsonError` is part of the diagnostic protocol.
Wove publishes each variant’s zero-based position as its diagnostic number.
Append new variants at the end. Reordering, inserting or removing variants
would change existing numbers.

Start output with `json_writer`. Pass the returned state, mutable output
bytes and a stack of `JsonWriteFrame` (one per open container) to each
operation. For example, call `json_begin_object`, `json_key`, `json_string`
and `json_end_object`, then `json_finish`. Closing calls borrow the stack
read-only. When the final error is `JsonWriteError:None`, `written` is the
length without a terminator. Discard output on error. The first failure
survives subsequent calls.
