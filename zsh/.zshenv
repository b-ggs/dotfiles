# Read by every zsh, including non-interactive ones like `ssh host cmd`, so
# tools in ~/.local/bin are found there too. Keep this fast and silent; the
# rest of the environment lives in .zshrc.
[[ ":$PATH:" == *":$HOME/.local/bin:"* ]] || export PATH="$HOME/.local/bin:$PATH"
