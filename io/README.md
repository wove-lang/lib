<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# POSIX I/O

## Writes

Import `lib:io/write`. `write_all` handles interrupted and partial writes
and leaves the descriptor open. `write_new_file` creates a private file
exclusively and attempts to remove incomplete output. Use NUL-free paths.

## Process capture

Import `lib:io/process`. Pass a nonempty executable name, NUL-terminated
arguments excluding argv[0], and mutable output to `run_process_capture`.
Use `run_process_capture_merged` to include stderr. Names without a slash
use PATH. Output is drained even after the buffer fills. Read the first
`length` bytes and check `overflow` for truncation.

`CaptureError` reports the host operation that failed. Its declaration
order is stable for diagnostic consumers. A child can exit unsuccessfully
with no host error. `child_status` is optional and may survive capture I/O
failure. `process_status` reports -1 on host failure, otherwise the exit
code or 128 plus the signal.

For file redirection import `lib:io/process/files.wove`. `start_process_files`
takes new stdout and optional stderr paths and an explicit environment.
The caller owns created files and must reap every positive pid even if
closing the parent descriptors failed. Use `poll_capture_child` or
`reap_capture_child` from `lib:io/process/child.wove`. A ready poll consumes
the result. Pending children still need a wait.

## Temporary directories

Import `lib:io/temp`. `create_temporary_directory "/prefix.XXXXXX"` uses
TMPDIR or /tmp when unset or empty. `create_under` takes an explicit
nonempty root and a single template component. Include the separator
in the root or at the start of the suffix. Failure returns an empty owner.
The caller owns the directory and removes it when finished.
