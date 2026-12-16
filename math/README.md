<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Portable unsigned arithmetic

Import `lib:math/uint128` on targets with 32-bit and 64-bit unsigned operations.
`IntegerMagnitude` stores four words from most to least significant
(`highest`, `upper`, `high`, `low`). Use `integer_from_word` to extend a
`u64` and `integer_low_word` to extract the low 64 bits.

Addition, subtraction, negation and `integer_multiply_add` wrap modulo
2^128. The latter takes a single-word factor and addend for radix accumulation.
`integer_multiply` returns the low bits and an overflow flag.
`integer_divide` takes a **nonzero** divisor and returns both quotient and
remainder. All operations use fixed storage.
