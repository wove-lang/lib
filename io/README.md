<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# POSIX I/O

## Writes

Import `lib:io/write`. `write_all` handles interrupted and partial writes
and leaves the descriptor open. `write_new_file` creates a private file
exclusively and attempts to remove incomplete output. Use NUL-free paths.
