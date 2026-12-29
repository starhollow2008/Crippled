# Agent Instructions

This is a Windows-first Blood workspace. `workspace.blood` lists the member packages. Application source must remain in Blood unless the user explicitly approves a narrowly scoped non-Blood adapter.

## Required workflow

1. **SPEC:** Treat `docs/behavior.md` as the behavioral source of truth. Before substantial changes, document states, transitions, inputs, outputs, validation, error cases, and edge cases there.
2. **TESTS:** Add tests before implementation. Run them and confirm they fail for the intended reason. A one-line fix may skip a new spec and initial failing test, but bug fixes should add a regression test.
3. **IMPLEMENT:** Make the smallest change that satisfies the spec. Run focused tests after each unit.
4. **REFACTOR:** Refactor only after the relevant tests are green. Preserve behavior and keep changes scoped.
5. **DOCUMENT:** Update README and the relevant architecture/behavior/roadmap docs when behavior or setup changes.
6. **REPORT:** Summarize changed files, commands/tests, results, and unresolved limitations. Never claim a build or test passed without its actual output.

## Repository safety and collaboration

- Inspect the working tree before editing. Preserve existing user changes; do not reset, clean, overwrite, or reformat unrelated files.
- For substantial repository work, prefer isolated worktrees for independent workstreams. Keep implementation and independent QA separate when delegation is available.
- Verify worker reports against actual diffs and test output before integrating or claiming completion.
- Keep dependencies, approvals, and integration sequential. Avoid rapid repeated status checks; poll long-running work at sensible intervals.
- Prefer exact failure output and concise plain-language updates. Do not churn branches or create commits/PRs unless requested.

## Blood workflow

- Read the installed Blood skill and relevant `blood guide` material before using unfamiliar syntax or APIs.
- Use `blood guide` for language laws, `blood guide std` for standard-library signatures, and `blood guide list` for available topics.
- Pin and test against Blood 0.0.26 until the project explicitly changes toolchain versions.
- Use `blood pkg lock` and `blood pkg fetch` after dependency changes.
- Run `blood check` and `blood test` after edits. Run `blood build explorer_shell.main -o dist\crippled-shell.exe` and `blood build explorer_desktop.main -o dist\crippled-desktop.exe` to verify Windows artifacts.
- Keep shell, desktop, and shared contracts separated according to `docs/architecture.md`.
- Do not add a package merely because it is planned. Add it when the implementation uses it, and document upstream toolchain limitations accurately.
