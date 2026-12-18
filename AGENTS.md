<!--
Copyright (c) 2026 wove contributors
SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Repository workflow

- Use `master` as the default branch and the base for pull requests.
- Use Conventional Commits for every commit subject and pull request title. Use `type: description` or `type(scope): description`, for example `docs: define repository workflow`.
- After the initial commit, make all changes on a separate branch and submit them through a pull request. Never push directly to `master`.
- Work only in your assigned folders. Use the assigned checkout as your working repository; do not substitute a temporary checkout or an unassigned worktree. Keep build output, scratch files, logs, and current delivery records in that checkout's `build/` directory.
- Before committing changes for a new or existing pull request, run `build/wovec format --git-changed` with the project profile. Include its formatting changes in the commit and run the relevant checks after formatting.
- When changing workflow action dependencies, regenerate `.github/workflows/actions.lock` with `gh actions-lock` and validate it with `gh actions-lock --verify`. Keep the lockfile machine-generated.

## Testing

- CI must always run against the published Wove nightly installed by `make nightly`.
  If publication or checksum verification fails, wait for a verified release and
  rerun CI. Never substitute a source build or another compiler in CI.

- Write tests inline in the Wove module they exercise. Mark each test function with
  `(@pragma (test))` and give it `(params)` and `(returns void)`.
- Name each test for the behavior it checks. Signal failure with a nonzero exit.
- Run `build/wovec test MODULE.wove` for each affected module. Use
  `build/wovec test MODULE.wove --list` to check test discovery.

## Copyright headers

- Start Wove source and fixtures with a named module whose first two metadata entries are
  `(@copyright "Copyright (c) 2026 wove contributors")` and
  `(@license "SPDX-License-Identifier: MIT OR Apache-2.0")`, in that order.
- Start other checked-in files with the same notices in their own comment syntax.
- Keep a shebang on the first line when present. Preserve the archived license texts verbatim.
