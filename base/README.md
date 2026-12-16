<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Base encodings

Set `"paths": {"lib": "vendor/wove-lib"}` in your project's `wovec.jsonc`,
adjusting the path to your checkout.

## Decimal integers

Import `lib:base/base10` for 32-bit and 64-bit writers and decimal reading.
The separate `lib:base/base10/wide128.wove` and `lib:base/base10/wide256.wove`
modules require target support for those widths. The latter requires C23.

- `write_decimal_u32 (&mut output) offset value` returns the optional end
  offset. Short buffers keep the fitting prefix. The same contract applies to
  the signed and unsigned 32, 64, 128 and 256-bit writers.
- `read_decimal_digits bytes start end max_prefix max_last` accepts unsigned
  ASCII digits up to a u32 limit supplied as its quotient and remainder by ten.
  The result contains validity, significant digit offset and magnitude.
- `read_bounded_decimal_spelling bytes start end maximum` accepts an arbitrary
  width using a canonical unsigned decimal bound and returns the optional
  first significant offset. All-zero inputs keep one zero. Handle signs before
  supplying the half-open digit span.

## Encoder

Both codecs implement `Encoder`. The default operations use lowercase Base16
and reversible Base62. Use the ordinary functions directly or bind the trait
in the calling module for type-qualified calls.

```lisp
(use wove-lib "lib:base/encoder" (only (type Encoder)))
(use wove-lib "lib:base/base62" (only (type Base62) base62_encode base62_encode_into))

(impl Encoder Base62
	(fn encode base62_encode)
	(fn encode_into base62_encode_into))

(fn example (params (out (mut []u8))) (returns (optional u32))
	(body (return (Base62:encode_into "foo" (&mut out) 0u32))))
```

`encode` returns owned bytes. `encode_into` takes the input, a mutable output
buffer and a starting byte offset. It returns the number of bytes written.
An invalid offset or insufficient space returns none and leaves the entire
buffer intact. Empty input fits at the end and writes zero bytes.

| Format | Owned | Caller buffer |
| --- | --- | --- |
| Lowercase hex | `base16_encode` | `base16_encode_into` |
| Uppercase hex | `base16_encode_upper` | `base16_encode_upper_into` |
| Reversible Base62 | `base62_encode` | `base62_encode_into` |
| Numeric Base62 | `base62_encode_padded` | `base62_encode_padded_into` |

For numeric Base62, pass the minimum width immediately after the input.
For example, `(call base62_encode_padded_into &digest 43u32 (&mut out) start)`
writes exactly 43 digits for a 32-byte digest. The writer needs no heap
allocation for up to 32 significant bytes.

## Base16

`base16_digit_value` decodes one ASCII byte in either case to an `i32` from 0 to 15, returning -1 for any other byte.

```lisp
(use wove-lib "lib:base/base16"
	(only base16_encode base16_encode_upper base16_decode base16_matches
		(value base16_alphabet) (value base16_upper)))
```

| Call | Result |
| --- | --- |
| `(call base16_encode "foo")` | `666f6f` |
| `(call base16_encode_upper "foo")` | `666F6F` |
| `(call base16_decode "666F6f")` | The three bytes of `foo` |
| `(call base16_matches "foo" "666f6f")` | `true`, with no temporary string |

Each byte becomes two digits, high nibble first. Decoding accepts either case
and rejects odd lengths, prefixes, separators and whitespace. Empty input
round trips. `base16_matches` compares the exact lowercase encoding used
by [assert_hex](../test/README.md).

## Base62

```lisp
(use wove-lib "lib:base/base62"
	(only base62_encode base62_decode base62_encode_padded base62_decode_padded
		base62_width base62_encode_u32 base62_decode_u32 (value base62_alphabet)))
```

The alphabet is `0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ`.
Case matters. The first byte is the most significant.

| Use | Encoding | Decoding |
| --- | --- | --- |
| Reversible bytes | `base62_encode` preserves each leading zero byte as one `0` digit. | `base62_decode` restores each such byte. Empty text represents empty bytes. |
| Numbers | `base62_encode_padded` takes a minimum digit count. | `base62_decode_padded` takes a minimum byte count. Both ignore leading zeroes in the input. |

For example, the bytes `00 00 3e` encode to `0010`. Numerically they represent
62, so a minimum width of zero gives `10` and a width of five gives `00010`.
Zero itself keeps one digit or byte. A minimum width never truncates the
value. Numeric decoding rejects empty text.

```lisp
(let text (call base62_encode_padded &digest 43u32))
(let result (call base62_decode_padded &text 32u32))
(if (owner:is-null result) (then (return false)))
(let bytes (move result.unwrap))
```

For unsigned integers, `base62_width` counts significant digits.
`(call base62_encode_u32 value (&mut output) start width)` writes into an
existing buffer, padding to exactly `width` digits. An invalid span or
insufficient width returns `false` and leaves the buffer intact.
`base62_decode_u32` returns an optional `u32` and rejects overflow.

## Storage and errors

Owned byte encoders take `&[]u8` and return an owned `[]u8`. Byte decoders return
`(optional []u8)` and reject invalid input as a whole. Encoded lengths must
fit in a `u32`. Base16 uses one linear pass. Base62 converts four bytes at a
time using groups of five digits, with inline scratch space for 32-byte
digests. Conversion of large numbers takes quadratic time.
