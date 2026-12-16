<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# POSIX paths

Import `lib:path/posix`. Paths are byte views. No operation accesses the filesystem.

- `directory_width` includes the last slash. `relative_start` skips a
  matching directory prefix at a component boundary.
- `join_file_path` resolves a request against a defining **file**, keeping
  repeated slashes, dots and parent components intact for symlink traversal.
  Empty requests yield an empty owner. `file_path_width` and `write_file_path`
  return an optional required size. A short buffer stays untouched.
- `normalize_rooted` processes components lexically, rejecting embedded NUL
  and stopping parent traversal at root. Start with a normalized absolute
  directory in the output buffer and pass its length as the base, or zero
  for root. Absolute requests replace the base. Allow base length plus
  request length plus one for scratch. Failure may modify scratch.
