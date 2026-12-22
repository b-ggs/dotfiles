# binds


# use emacs mode i think???
# https://unix.stackexchange.com/a/197841
bindkey -e
bindkey "^P" history-beginning-search-backward
bindkey "^N" history-beginning-search-forward


# env

# Drop duplicates, keeping the first entry. ~/.local/bin is also added in
# .zshenv, but macOS's path_helper moves it behind the system paths in login
# shells, so prepending it again here moves it back to the front.
typeset -U path PATH

export PATH="$HOME/.bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.local/opt/go/bin:$PATH"
export PATH="/usr/local/sbin:$PATH"

export LANG="en_US.UTF-8"
export SHELL="$(which zsh)"

if [[ -n "$(command -v nvim 2> /dev/null)" ]]; then
  export EDITOR="nvim"
elif [[ -n "$(command -v vim 2> /dev/null)" ]]; then
  export EDITOR="vim"
else
  export EDITOR="vi"
fi

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

export BUILDKIT_PROGRESS=plain

# functions

__pill_text() {
    local text="$1"
    local color="$2"

    local foreground_color_start="\033[38;5;${color}m"
    local background_color_start="\033[48;5;${color}m"
    local reset_color="\033[0m"
    local black_text_color="\033[30m"

    local pill_start="${foreground_color_start}${reset_color}"
    local pill_end="${foreground_color_start}${reset_color}"

    echo -e "${pill_start}${background_color_start}${black_text_color}${text}${reset_color}${pill_end}"
}

__print_and_execute() {
  echo "$@" >&2
  "$@"
}


listwatch() {
  while true; do
    "${@:2}";
    sleep $1;
  done
}


# aliases

alias poi='__print_and_execute poetry sync'
alias pos='__print_and_execute eval $(poetry env activate)'

povenvpath() {
  poetry env info | awk '/^Path:/{print $2; exit}'
}

podestroyvenv() {
  deactivate 2> /dev/null
  local venvpath=$(povenvpath)
  if [[ -n "$venvpath" ]]; then
    rm -rf "$venvpath"
  else
    echo "No venv found" >&2
  fi
}

alias van='__print_and_execute python3 -m venv .venv'
alias vac='__print_and_execute source .venv/bin/activate'
alias vad='__print_and_execute deactivate'

alias home='__print_and_execute cd $HOME'
alias dev='__print_and_execute cd $HOME/dev'
alias b-ggs='__print_and_execute cd $HOME/dev/b-ggs'
alias dotfiles='__print_and_execute cd $HOME/.files'
alias dotfilesprivate='__print_and_execute cd $HOME/.files-private'
alias dump='__print_and_execute mkdir -p $HOME/.dump && cd $HOME/.dump'
alias dotbin='__print_and_execute cd $HOME/.bin'
alias Downloads='__print_and_execute cd $HOME/Downloads'
alias Desktop='__print_and_execute cd $HOME/Desktop'
alias Documents='__print_and_execute cd $HOME/Documents'

alias known-hosts='__print_and_execute $EDITOR $HOME/.ssh/known_hosts'
alias ssh-config='__print_and_execute cd $HOME/.ssh-config'
alias authorized-keys='__print_and_execute cd $HOME/.authorized-keys'

alias sshforward='__print_and_execute ssh -L 8000:localhost:8000 -L 8143:localhost:8143 -L 8823:localhost:8823 -L 5678:localhost:5678 -L 3000:localhost:3000 -L 8086:localhost:8086 -L 5432:localhost:5432 -L 8080:localhost:8080 -L 8082:localhost:8082 -L 8001:localhost:8001 -CNT '

alias tmpdir='__print_and_execute cd $(mktemp -d)'

alias mount-ripley='__print_and_execute sshfs ripley:/ ~/mnt/ripley -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,volname=ripley,noappledouble'
alias unmount-ripley='__print_and_execute umount ~/mnt/ripley'

# fzf

# Change default fzf command to use rg
export FZF_DEFAULT_COMMAND='rg --files --hidden'
# Use 16-color colorscheme
export FZF_DEFAULT_OPTS="--color 16"


# omz

export ZSH="$HOME/.oh-my-zsh"

plugins=(git fzf)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  echo "$(__pill_text WARN 3) Oh My Zsh not found"
fi


# darwin

if [[ "$(uname)" = "Darwin" ]]; then
  # Homebrew
  if [ "$(arch)" = "arm64" ] && [[ -d "/opt/homebrew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    echo "$(__pill_text OK 2) arm64 Homebrew"
  else
    echo "$(__pill_text WARN 3) On Darwin but Homebrew not found"
  fi


  # OrbStack
  if [[ -d "$HOME/.orbstack" ]]; then
    source ~/.orbstack/shell/init.zsh 2>/dev/null || :
    echo "$(__pill_text OK 2) OrbStack"
  else
    echo "$(__pill_text WARN 3) On Darwin but OrbStack not found"
  fi
fi


# uv

if [[ -n "$(command -v uv 2> /dev/null)" ]]; then
  eval "$(uv generate-shell-completion zsh)"
  echo "$(__pill_text OK 2) uv"
else
  echo "$(__pill_text WARN 3) uv not found"
fi


# fnm

FNM_PATH="$HOME/.local/share/fnm"
if [[ -d "$FNM_PATH" ]]; then
  export PATH="$FNM_PATH:$PATH"
fi

if command -v fnm > /dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
  echo "$(__pill_text OK 2) fnm"
else
  echo "$(__pill_text WARN 3) fnm not found"
fi


# just

if command -v just > /dev/null 2>&1; then
  eval "$(just --completions zsh)"
  if [[ -f $HOME/.config/just/justfile ]]; then
    echo "$(__pill_text OK 2) just"
  else
    echo "$(__pill_text WARN 3) global justfile not found"
  fi
else
  echo "$(__pill_text WARN 3) just not found"
fi


# bat

if command -v bat > /dev/null 2>&1; then
  alias cat='bat'
  echo "$(__pill_text OK 2) bat"
elif command -v batcat > /dev/null 2>&1; then
  # Debian/Ubuntu package installs the binary as `batcat`
  alias cat='batcat'
  echo "$(__pill_text OK 2) bat"
else
  echo "$(__pill_text WARN 3) bat not found, falling back to cat"
fi


# eza

if command -v eza > /dev/null 2>&1; then
  alias ls='eza'
  echo "$(__pill_text OK 2) eza"
else
  echo "$(__pill_text WARN 3) eza not found, falling back to ls"
fi


# private zshrc

if [ -f "$HOME/.private.zshrc" ]; then
  source "$HOME/.private.zshrc"
  echo "$(__pill_text OK 2) private zshrc"
else
  echo "$(__pill_text WARN 3) private zshrc not found"
fi


# keychain

if command -v keychain > /dev/null 2>&1 && [[ -d "$HOME/.keychain" ]]; then
  local default_keyfile=$HOME/.ssh/id_ed25519
  local default_keychain_shellenv=$HOME/.keychain/$(hostname)-sh

  if [[ ! -f "$default_keyfile" ]]; then
    echo "$(__pill_text WARN 3) default keyfile not found"
    return
  fi

  if [[ -f "$default_keychain_shellenv" ]]; then
    source "$default_keychain_shellenv"
  fi

  if [[ $(keychain -l | grep $default_keyfile) ]] 2> /dev/null ; then
    echo "$(__pill_text OK 2) default SSH key loaded in keychain"
  else
    echo "$(__pill_text WARN 3) default SSH key not loaded in keychain"
  fi
else
  echo "$(__pill_text WARN 3) keychain not found"
fi


# rs-fortune

if command -v rs-fortune > /dev/null 2>&1 && command -v boxes > /dev/null 2>&1; then
  # Show a fortune every 30 minutes
  local fortune_stamp="/tmp/.rs-fortune-stamp"
  if [[ ! -f "$fortune_stamp" ]] || [[ -n $(find "$fortune_stamp" -mmin +30) ]]; then
    # Debian and Ubuntu may ship boxes older than 2.3.0, which lacks ansi-rounded.
    local boxes_design="stone"
    if boxes -l 2> /dev/null | grep -q '^ansi-rounded$'; then
      boxes_design="ansi-rounded"
    fi

    touch "$fortune_stamp"
    echo
    FORTUNE_FILE="$HOME/.files/rs-fortune/fortunes.txt" rs-fortune | fmt -w $((COLUMNS - 4)) | boxes -d "$boxes_design"
  fi
fi


# starship

if command -v starship > /dev/null 2>&1; then
  eval "$(starship init zsh)"
else
  echo "$(__pill_text WARN 3) starship not found"
fi
