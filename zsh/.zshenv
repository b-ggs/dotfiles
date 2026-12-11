# Read by every zsh, including non-interactive ones like `ssh host cmd`, so
# tools in ~/.local/bin are found there too. Keep this fast and silent; the
# rest of the environment lives in .zshrc.
[[ ":$PATH:" == *":$HOME/.local/bin:"* ]] || export PATH="$HOME/.local/bin:$PATH"

# fnm's default Node, for shells that don't run `fnm env` (that's done in
# .zshrc for interactive shells and takes precedence there).
fnm_default_bin="$HOME/.local/share/fnm/aliases/default/bin"
if [[ -d "$fnm_default_bin" && ":$PATH:" != *":$fnm_default_bin:"* ]]; then
  export PATH="$fnm_default_bin:$PATH"
fi
unset fnm_default_bin
