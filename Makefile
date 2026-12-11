zsh-configure:
	test -d $$HOME/.oh-my-zsh || git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git $$HOME/.oh-my-zsh

# Fedora doesn't ship chsh by default, so use usermod. The zsh package
# registers itself in /etc/shells on Fedora and Debian. Skips with a warning
# where usermod or sudo is missing, e.g. in minimal containers.
zsh-login-shell:
	@zsh_path="$$(command -v zsh)"; user="$$(id -un)"; \
	if [ "$$(getent passwd "$$user" | cut -d: -f7)" = "$$zsh_path" ]; then \
	  :; \
	elif ! grep -qx "$$zsh_path" /etc/shells; then \
	  echo "$$zsh_path is not in /etc/shells, not changing the login shell" >&2; \
	elif ! command -v usermod >/dev/null 2>&1; then \
	  echo "usermod not found, not changing the login shell" >&2; \
	elif [ "$$(id -u)" -eq 0 ]; then \
	  usermod -s "$$zsh_path" "$$user"; \
	elif command -v sudo >/dev/null 2>&1; then \
	  sudo usermod -s "$$zsh_path" "$$user"; \
	else \
	  echo "sudo not found, not changing the login shell" >&2; \
	fi

linux-install:
	@. /etc/os-release && case "$$ID" in \
	  fedora) ./install/fedora.sh ;; \
	  *) ./install/debian.sh ;; \
	esac

linux-configure: zsh-configure git-configure gh-configure agents-configure
	stow --restow bin claude ctags git herdr just nvim opencode ripgrep tealdeer tmux zsh
	make nvim-restore
	make zsh-login-shell

macos-configure: zsh-configure git-configure gh-configure swiftbar-configure agents-configure
	stow --restow bin claude ctags git hammerspoon herdr just kitty nvim opencode ripgrep tealdeer tmux zsh
	make nvim-restore

# Pre-create so stow links individual files instead of folding these
# directories (which hold runtime state) into the repo.
agents-configure:
	mkdir -p $$HOME/.claude $$HOME/.config/opencode

git-configure:
	git/configure

swiftbar-configure:
	defaults write com.ameba.SwiftBar PluginDirectory $$HOME/.files/swiftbar

gh-configure:
	gh alias delete --all
	gh alias import --clobber ./gh/aliases.yml

check-unix:
	@make check-darwin || make check-linux

check-darwin:
	test "$$(uname)" = "Darwin"

check-gnu-linux: check-linux
	test "$$(uname -o)" = "GNU/Linux"

check-termux: check-linux
	test ${PREFIX} = "/data/data/com.termux/files/usr"
	test "$$(uname -o)" = "Android"

check-linux:
	test "$$(uname)" = "Linux"

brew-bundle:
	cd homebrew && brew bundle --verbose

nvim-update: nvim-lazy-update nvim-mason-update

# Check out the plugin commits pinned in lazy-lock.json
nvim-restore:
	nvim --headless "+Lazy! restore" +qa

nvim-lazy-update:
	nvim --headless "+Lazy! update $(PLUGINS)" +qa

nvim-mason-update:
	nvim --headless +MasonToolsUpdateSync +MasonLock +qa

format:
	find . -name "*.lua" | xargs npx @johnnymorganz/stylua-bin
