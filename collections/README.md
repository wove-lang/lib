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
