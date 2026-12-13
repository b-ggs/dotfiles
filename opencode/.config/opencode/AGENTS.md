# Global agent instructions

Shared by OpenCode (`~/.config/opencode/AGENTS.md`) and Claude Code
(imported from `~/.claude/CLAUDE.md`). Managed in `~/.files`.

## Working style

- Prefer small, focused changes. Don't refactor or reformat unrelated code.
- Match the existing conventions of the project you're in.
- When a decision is ambiguous and costly to undo, ask; otherwise pick a sensible default and say so.
- Use American English spelling and conventions in prose, comments, and docs.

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

## Git

- Don't commit or push unless asked.
- Never commit secrets (API keys, tokens, `.env` files).
