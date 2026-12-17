<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Collections

## HashIndex

Use a hash index when a table already owns its records and assigns stable
`u32` IDs. The index stores a hash and ID per insertion. The caller chooses
the hash function, checks candidate equality and controls record order.

Set the `lib` path to this checkout in `wovec.jsonc`. This example indexes
two records with the same hash and looks up a value in the original array.

```lisp
(use wove-lib "lib:collections/hash_index"
	(only (type HashIndex) hash_index hash_index_insert hash_index_candidates
		hash_index_next hash_index_len))

(fn lookup (params (index &HashIndex) (records &[]u32) (hash u32) (key u32))
	(returns (optional u32))
	(body
		(let-mut cursor (call hash_index_candidates &index hash))
		(while true
			(body
				(let candidate (call hash_index_next &index (&mut cursor)))
				(if candidate.none? (then (return (optional:none u32))))
				(if (:eq? records[candidate.unwrap] key)
					(then (return (optional:some candidate.unwrap))))))))

(fn example (params) (returns (optional u32))
	(body
		(let records ([]u32{2}:new 10u32 20u32))
		(let-mut index (call hash_index))
		(call hash_index_insert (&mut index) 7u32 0u32)
		(call hash_index_insert (&mut index) 7u32 1u32)
		(return (call lookup &index &records 7u32 10u32))))
```

The example returns record ID zero after checking ID one. Each cursor yields
all insertions with the requested full hash, newest first. Duplicate IDs count
separately in `hash_index_len`. Use a cursor with the index that created it
and finish the search before inserting again.

Use `(call hash_index)` for an unknown count. When the number of records is known,
import `hash_index_with_capacity` and call `(call hash_index_with_capacity count)`.
The new index is empty and can accept at least `count` insertions before
growing. Zero is valid. The largest representable power-of-two capacity is
2³¹ entries. Larger requests fail checked arithmetic before allocation.
`hash_index_capacity` reports the total capacity, including occupied slots.

The index is append-only. Bucket heads and entries share one allocation
that doubles when full. Searches allocate nothing. With well-distributed hashes, insertion takes amortized
constant time and a lookup takes expected constant time plus the number
of matches. A single crowded bucket can require a linear scan.

## HashSet and HashMap

Use `lib:collections/hash_set` for distinct copyable keys and
`lib:collections/hash_map` to associate each key with a copyable value.
Both use the same insertion-ordered set of keys backed by `HashIndex`.
The collections support insertion and lookup. They do not remove entries.

Pass the same two functions to every operation on a collection. The hash
function takes a key and returns a `u32`. Equality takes two keys and returns
a `bool`. Equal keys must have equal hashes and both operations must stay
stable. For struct keys you can also bind those functions to the `Hash` and
`Equals` traits in `lib:collections/key`. For example, bind a comparison
function with `(impl Equals Key (fn eq? same_key))` and call it as
`(key.eq? other)`. Trait implementations are local to the declaring module,
so generic calls take the functions explicitly.

```lisp
(use wove-lib "lib:collections/hash_map"
    (only hash_map hash_map_insert hash_map_get))

(fn code (params (n u32)) (returns u32) (body (return n)))
(fn same (params (a u32) (b u32)) (returns bool) (body (return (:eq? a b))))

(fn example (params) (returns (optional i32))
    (body
        (let-mut map (call (specialize hash_map u32 i32)))
        (let fresh (call (specialize hash_map_insert u32 i32 code same)
            (&mut map) 7u32 42i32))
        (return (call (specialize hash_map_get u32 i32 code same) &map 7u32))))
```

`hash_map_insert` returns true for a new key and false for a replacement.
`hash_map_get` returns none for a missing key. Use `hash_map_len` with the
key and value types to count distinct keys.

Create a set with `(call (specialize hash_set u32))`. Specialize
`hash_set_insert` and `hash_set_find` with `u32 code same`. Insert returns a
stable zero-based position, including on repeated insertion. Find returns
an optional position. Specialize `hash_set_len` with the key type.

## HashFilter

Use `lib:collections/hash_filter` to skip groups that cannot contain a key.
Start with `hash_filter_empty` and combine each `hash_filter_single(hash)`
with `hash_filter_union`. Pass the resulting word and the query singleton to
`hash_filter_may_contain`. Check exact keys on every positive result.
The filter uses the low six bits of each hash. A zero word means
`hash_filter_unknown` and permits every query, including after saturation.

## Reservation and reuse

`hash_map_with_capacity K V` and `hash_set_with_capacity K` accept a minimum
entry count with the same rounding and overflow rules as the index.
`hash_map_contains` and `hash_set_contains` take the same specializations and
arguments as the corresponding lookups.

Use `hash_map_get_or_insert` with the same arguments as `hash_map_insert` to
keep the first value associated with a key. It returns the stored value in
one lookup. The default argument is evaluated even on a hit.

`hash_index_clear`, `hash_set_clear K` and `hash_map_clear K V` accept a mutable
borrow and retain allocated storage. Clearing invalidates all cursors and
ordinals. It visits only the live prefix and does not erase the old bytes.

## Caller-owned keys

When the records themselves are copyable keys, use
`(call (specialize hash_index_find K same) &index &rows hash key)`. This
returns the newest equal record ID or none. Every indexed ID must address
a live element of the supplied array.

For byte strings, import `lib:collections/byte_keys`. `bytes_hash` returns the
FNV-1a digest and `bytes_equal` compares complete byte views.
`(call bytes_get_or_insert (&mut index) &rows id)` indexes a row of a
`[][]u8` table and returns the first equal row ID. Keep the table and
indexed bytes stable until clear. No byte strings are copied into the index.

## Integer keys

Import `u32_hash` and `u32_equal` or `i32_hash` and `i32_equal` from
`lib:collections/integer_keys` for `HashSet` and `HashMap`. The hash preserves
the complete bit pattern, including negative signed keys.

```lisp
(call (specialize hash_set_contains u32 u32_hash u32_equal) &rows id)
```

## Sorting

Import `lib:collections/sort` for an allocation-free, unstable heapsort.
`(call (specialize sort u32 less) (&mut values))` orders a mutable slice
using a strict comparison on two copyable elements. Sorting takes O(n log n)
comparisons and O(1) extra space.

For borrowed context or fallible comparisons, initialize a cursor with
`(call sort_begin count)` where `count` is the prefix length. While
`(call sort_pending &cursor)`, compare the elements at `cursor/left` and
`cursor/right`. Pass the result to
`(call (specialize sort_step T) (&mut cursor) (&mut values) less)`.
On error, stop before stepping. The prefix remains a permutation of the
original values and may be partially sorted. Keep the slice unchanged
between steps.

## Capacity

`lib:collections/capacity` provides `capacity_u32 current needed` and
`capacity_i32 current needed` for nonnegative sizes. Both double from the
current size, start an empty allocation at one and use the exact requirement
when the next doubling would overflow. They never shrink or allocate.
