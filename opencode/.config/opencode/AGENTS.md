# Global agent instructions

Shared by OpenCode (`~/.config/opencode/AGENTS.md`), Codex (symlinked as
`~/.codex/AGENTS.md`), and Claude Code (imported from `~/.claude/CLAUDE.md`).
Managed in `~/.files`.

## Working style

- Prefer small, focused changes. Don't refactor or reformat unrelated code.
- Match the existing conventions of the project you're in.
- Write code for human readers. Use the standards, idioms, and patterns an
  experienced developer in that language would use: descriptive names, focused
  functions, and straightforward control flow over clever or dense code.
- Keep comments sparse. Comment on why, when the code can't make it clear, and
  don't restate what the code does.
- Avoid anything that looks like generic AI output:
  - Code: no speculative abstractions, needless wrappers or helpers, defensive
    checks for cases that can't happen, or leftover narration of the change.
  - UI: follow the project's design system. Without one, make deliberate choices
    that fit the product instead of stock defaults such as purple gradients,
    glowing or glassy cards, emoji as icons, a card around everything, and
    vague marketing copy.
- When a decision is ambiguous and costly to undo, ask; otherwise pick a sensible default and say so.
- Use American English spelling and conventions in prose, comments, and docs.
- When I point you to another project, file, or resource as a reference or for
  inspiration, use it only as input. Don't name or describe it in anything you
  produce (code, comments, commit messages, PR descriptions, docs, UI copy)
  unless I ask you to.

## Subagents

- Use subagents liberally. Delegate codebase exploration, research, and
  independent subtasks to them rather than doing everything in the main
  context, and launch independent subagents in parallel.
- Keep the main context for coordination, decisions, and final edits.
- Skip delegation for trivial lookups or edits that take only a few tool calls.
- Match the subagent's model to the task. Use the smallest fast model (e.g.,
  Haiku for Claude) for simple, mechanical work: file and code searches,
  lookups, summarizing known content, running commands and reporting output.
  Reserve the most capable model (e.g., Opus) for work that needs judgment:
  design, debugging, code review, and writing nontrivial code.

## Scratchpad

- Keep scratch files (notes, intermediate results, throwaway scripts, outputs) in
  `~/.local/state/agents/scratchpad/<project>/`, where `<project>` is the
  basename of the working directory. Create it if it doesn't exist.
- Use it instead of `/tmp` or any session-specific scratchpad directory the harness
  provides, since those are cleared on reboot and their contents are lost.
- When naming a scratch file to the user, give its full absolute path.

## Tooling

- For Python, use `uv`: `uv run` for scripts, `uvx` for one-off tools, and
  `uv run --with <pkg>` (or inline script metadata) for dependencies. Don't use
  bare `pip` or install into the system Python.
- When a task needs a utility that isn't installed on the host, don't install it
  system-wide. Use `uvx`/`uv run --with` if it's available as a Python package;
  otherwise run it in a throwaway Docker container (`docker run --rm ...`).
- Commands may run in zsh, my login shell, with my aliases loaded (`cat` is `bat`,
  `ls` is `eza`). Claude Code is set to use bash. Write commands that work in both:
  quote globs meant for a program (`--include='*.ts'`), and don't rely on unquoted
  variables splitting into words; use an array, or `$(cmd)` inline. Run anything
  longer than a few lines with `bash <<'EOF' … EOF`. Use `command cat` or
  `command ls` when the output is parsed.
- If a check prints nothing or skips everything, treat it as not run.

## Git

- Don't commit or push unless asked.
- Never commit secrets (API keys, tokens, `.env` files).
