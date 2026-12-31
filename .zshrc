# # поиск причины мендленной работы
# zmodload zsh/zprof

setopt interactivecomments

# Shell integrations
# if [[ $(uname -m) == "arm64" ]]; then  # Other way to check macos
if [[ -f "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

if [[ -f "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
  # If you're using brew in linux, you'll want this enabled
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

if [[ "$(uname)" == "Darwin" ]]; then
    OS_NAME="macos"
else
    OS_NAME=$(. /etc/os-release && echo "$ID")
fi

# Terminal configs for kitty
if test -n "$KITTY_INSTALLATION_DIR"; then
  export KITTY_SHELL_INTEGRATION="enabled"
  autoload -Uz -- "$KITTY_INSTALLATION_DIR"/shell-integration/zsh/kitty-integration
  kitty-integration
  unfunction kitty-integration
fi

# podman
if [[ "$(uname)" == "Linux" ]] && [[ -S "$XDG_RUNTIME_DIR/podman/podman.sock" ]]; then
  export DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock
fi

# Node js macos
if [[ $(uname -m) == "arm64" ]]; then
  export PATH="/opt/homebrew/opt/node@22/bin:$PATH"
fi

export GPG_TTY="$TTY"

if [ "$OS_NAME" = "linuxmint" ] || [ "$OS_NAME" = "cachyos" ] || [ "$OS_NAME" = "macos" ]; then
  # main machine
  export LOCALE_ARCHIVE=/usr/lib/locale/locale-archive
else
  # inside container
fi

tunnel-on() {
    local target="${1}"
 
    # Останавливаем все предыдущие экземпляры ssh-tunnel@*, чтобы освободить порт 1080
    systemctl --user stop 'ssh-tunnel@*' 2>/dev/null
 
    # Запускаем туннель к выбранному серверу
    systemctl --user start "ssh-tunnel@${target}"
    echo "Туннель запущен через сервер: ${target} (127.0.0.1:1080)"
 
    nohup google-chrome-stable \
        --user-data-dir="$HOME/.config/chrome-tunnel-proxy" \
        --proxy-server="socks5://127.0.0.1:1080" \
        --host-resolver-rules="MAP * ~NOTFOUND , EXCLUDE 127.0.0.1" \
        >/dev/null 2>&1 &!
}

tunnel-off() {
    systemctl --user stop 'ssh-tunnel@*'
    echo "Все туннели остановлены"
}

tunnel-status() {
    local active_unit
    active_unit=$(systemctl --user list-units --type=service --state=running 'ssh-tunnel@*' --no-legend | awk '{print $1}')

    if [ -n "$active_unit" ]; then
        echo "Активный юнит: $active_unit"
        echo -n "Внешний IP: "
        curl -s --max-time 4 --proxy socks5h://127.0.0.1:1080 https://ifconfig.me && echo "" || echo "Ошибка соединения"
    else
        echo "Туннель выключен"
    fi
}

# Rust locally
export PATH="$HOME/.cargo/bin:$PATH"

# You may need to manually set your language environment
if [ "$OS_NAME" = "debian" ] || [ "$OS_NAME" = "cachyos" ]; then
  # main machine
  export LANG=en_US.UTF-8
  export LC_ALL=en_US.UTF-8
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

if [ ! -d "$HOME/.cache/zinit/completions" ]; then
  mkdir -p "$HOME/.cache/zinit/completions"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab
zinit wait lucid for MichaelAquilina/zsh-autoswitch-virtualenv

# Add in snippets
zinit snippet OMZP::git
zinit snippet OMZP::direnv
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx
zinit snippet OMZP::rust
zinit snippet OMZP::command-not-found

typeset -U fpath

autoload -Uz compinit && compinit

zinit cdreplay -q

# Keybindings
bindkey -v # VIM MODE
bindkey "^p" history-search-backward
bindkey "^n" history-search-forward
bindkey "^[w" kill-region
bindkey "^f" autosuggest-accept
export KEYTIMEOUT=1

# edit command
export EDITOR='nvim'
autoload edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

export VI_MODE_SET_CURSOR=true

function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]]; then
    echo -ne '\e[2 q'
  else
    echo -ne '\e[6 q'
  fi
}
zle -N zle-keymap-select

function zle-line-init() {
  zle -K viins
  echo -ne '\e[6 q'
}
zle -N zle-line-init

# Yazi setup
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
# Yazi setup

# yank
function vi-yank-clipboard {
  zle vi-yank
  if command -v pbcopy >/dev/null 2>&1; then
    echo -n "$CUTBUFFER" | pbcopy
  elif command -v xclip >/dev/null 2>&1; then
    echo -n "$CUTBUFFER" | xclip -selection clipboard
  elif command -v xsel >/dev/null 2>&1; then
    echo -n "$CUTBUFFER" | xsel --clipboard --input
  fi
}
zle -N vi-yank-clipboard
bindkey -M vicmd 'y' vi-yank-clipboard

# Suffix aliases
alias -s md="bat"
alias -s go="$EDITOR"
alias -s rs="$EDITOR"
alias -s yaml="bat -l yaml"
command -v jless >/dev/null 2>&1 && alias -s json="jless"

# Global aliases
alias -g NE='2>/dev/null'  # example `df -h / NE` instead `df -h / 2> /devnull`
alias -g ND='>/dev/null'
alias -g NUL='>/dev/null 2>1'
alias -g L='| less'

# History
HISTSIZE=15000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styling
zstyle ":completion:*" matcher-list "m:{a-z}={A-Za-z}"
zstyle ":completion:*" list-colors "${(s.:.)LS_COLORS}"
zstyle ":completion:*" menu no
zstyle ":fzf-tab:complete:cd:*" fzf-preview "eza --icons=always -1 --color=always $realpath"
zstyle ":fzf-tab:complete:code:*" fzf-preview "eza --icons=always -1 --color=always $realpath"
zstyle ":fzf-tab:complete:__zoxide_z:*" fzf-preview "eza --icons=always -1 --color=always $realpath"

# update one command
up() {
    local use_pacman=1 use_nfu=1 arg

    for arg in "$@"; do
        case $arg in
            -p|--no-pacman) use_pacman=0 ;;
            -n|--no-nfu)    use_nfu=0 ;;
            *)
                echo "Использование: up [-p|--no-pacman] [-n|--no-nfu]" >&2
                return 1
                ;;
        esac
    done

    local stamp="$HOME/.cache/rate-mirrors.date"
    local today=$(date +%F)

    if [[ "$(cat "$stamp" 2>/dev/null)" != "$today" ]]; then
        sudo cachyos-rate-mirrors || return
        mkdir -p "$HOME/.cache"
        echo "$today" >| "$stamp"
    else
        echo "Зеркала сегодня уже обновлялись, пропускаю"
    fi

    if (( use_pacman )); then
        sudo pacman -Syu || return
    fi

    if (( use_nfu )); then
        nfu || return
    fi

    hms && rm -rf "$HOME/.cache/oh-my-posh" && exec zsh
}

# home-manager switch
hms() {
  local log rc cmd target

  case $HOST in
    zimkaa)   target=zimkaa ;;
    cachyos)  target=hp ;;
    *) echo "Неизвестная машина: $HOST"; return 1 ;;
  esac

  log=$(mktemp)
  echo "→ Конфигурация: $target"

  # script даёт псевдотерминал: через пайп nix отключает прогресс скачивания
  script -qec "home-manager switch -b backup --flake $HOME/.dotfiles#$target" "$log"
  rc=$?

  if (( rc == 0 )); then
    cmd=$(grep -aoE '/nix/store/[a-z0-9]+-non-nixos-gpu/bin/non-nixos-gpu-setup' "$log" | tail -1)
    if [[ -n $cmd ]]; then
      echo "\n→ Обновляю GPU-драйверы: sudo $cmd"
      sudo "$cmd"
    fi
  fi

  rm -f "$log"
  return $rc
}

## git clone to directory
gcld() {
  # Берем имя репозитория из URL (удаляем .git и всё до последнего слэша)
  local repo_url=$1
  local repo_name=$(basename "$repo_url" .git)
  # Клонируем в структуру имя/имя
  git clone "$repo_url" "$repo_name/$repo_name" || return
  # устанавливаем помошника и сеттиги (внутри изолированной среды изменен HOME потому конфиги надо передать)
  {
    (cd "$repo_name" && agent-new .) &&
    mkdir -p "$HOME/.agent-homes/Projects__${repo_name}/.config/worktrunk" &&
    cp "$HOME/.config/worktrunk/config.toml" "$HOME/.agent-homes/Projects__${repo_name}/.config/worktrunk/" 2>/dev/null
  } || true
  cd "$repo_name/$repo_name"
}

psmem() {
    for f in /proc/[0-9]*/status; do awk '/^Name/{n=$2} /^VmRSS/{r=$2} /^VmSwap/{s=$2} END{if(r+s>100000) printf "%7d MB  rss=%d swap=%d  %s\n",(r+s)/1024,r/1024,s/1024,n}' $f 2>/dev/null; done | sort -rn | head -20
    free -h
}

gpgcreate() {
  local f=$(fd -HI -d 1 -t f | fzf)
  gpg -c --no-symkey-cache "$f"
}

gpgedit() {
  local f=$(fd -HI -d 1 -e gpg | fzf) tmp=/dev/shm/pw.$$ pw
  read -rs "pw?Пароль: "; echo
  _gpg() { print -r -- "$pw" | gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 --no-symkey-cache "$@"; }

  _gpg -d -o "$tmp" "$f" || { echo "Неверный пароль"; unset pw; return 1; }
  ${EDITOR:-nvim} "$tmp"
  if _gpg -c -o "$f.new" "$tmp"; then
    cp "$f" "$f.bak" && mv "$f.new" "$f"
  else
    echo "Шифрование не удалось, старый файл не тронут"
  fi
  shred -u "$tmp"
  unset pw
}

gpgread() {
  local f out
  f=$(fd -HI -d 1 -e gpg | fzf) || return

  if ! out=$(gpg -d --quiet --no-symkey-cache "$f" 2>/dev/null) || [[ -z $out ]]; then
    echo "Неверный пароль или не удалось расшифровать: $f" >&2
    return 1
  fi

  print -r -- "$out" | nvim -n -R -i NONE -
  unset out

  setsid -f sh -c 'sleep 30; printf " " | wl-copy; sleep 1; noctalia msg clipboard-clear' >/dev/null 2>&1
}

# nix flake update: только входы, нужные этой ОС
nfu() {
  local -a in=(nixpkgs home-manager) fresh
  local stamp=${XDG_STATE_HOME:-$HOME/.local/state}/nfu/nix-index-database
  case $OSTYPE in
    linux*)
      in+=(nixpkgs-stable)
      # База nix-index выходит раз в неделю: обновляем не чаще раза в 7 дней
      fresh=($stamp(Nmd-7))
      (( $#fresh )) || in+=(nix-index-database)
      ;;
    darwin*) in+=(nix-darwin nix-homebrew homebrew-core homebrew-cask homebrew-bundle) ;;
  esac
  nix flake update $in --flake ~/.dotfiles || return
  # Отметку ставим только после успешного обновления
  if (( $in[(Ie)nix-index-database] )); then
    mkdir -p ${stamp:h} && touch $stamp
  fi
}

# alias telegram='Telegram'
alias docker='podman'
alias t='task'
alias n='nvim'
alias c='clear'  # Use ctrl + l
alias vc='nvim --clean'  # for too long text file

alias ds='devpod ssh'
alias dst='devpod stop'
alias dsd='devpod delete'
alias sr='source ~/.zshrc'
alias ta='tmux attach -t work'
alias td='tmux detach'
alias tn='tmux new -As work'
alias gpf='git push --force-with-lease'
alias amgp='amend && gpf'
alias amgpnv='amendnv && gpf'
alias amend='git commit --amend'
alias amendnv='git commit --amend --no-verify'
alias ws='wt switch'
alias wl='wt list'

alias sr='source ~/.zshrc'  # source reload
alias ve='. ./.venv/bin/activate'  # short cut for venv activate
alias ls="eza --icons=always"
alias la="ls -lAhg"
alias las="ls -lAhg --sort oldest"
alias cr="cargo run --release"
alias ct='cargo test'
alias ctc="cargo test && cargo clippy --all-targets --fix --allow-dirty && cargo fmt"
alias lg='lazygit'
command -v lazydocker >/dev/null 2>&1 && alias ld="lazydocker"
alias rm='rm -i'
alias md='mkdir'
alias diff='diff --color=always'

alias my_tmux="
tmux new -As labs -d
tmux new-window -a -t labs:1
tmux new-window -a -t labs:2
tmux new-window -a -t labs:3
tmux new-window -a -t labs:4
tmux rename-window -t labs:3 turn
tmux rename-window -t labs:4 dakr
tmux send-key -t labs:2 'btop' enter
tmux attach -t labs"

# node version manager
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# autoconfig fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

_ssh_ensure_keys() {
  [[ -z "$SSH_CONNECTION" && -z "$SSH_TTY" ]] || return 0
  [[ -n "$SSH_AUTH_SOCK" ]] || return 0
  local loaded
  loaded="$(ssh-add -l 2>/dev/null)" || loaded=""

  local key fp
  for key in "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ed25519_git"; do
    [[ -f "$key" ]] || continue
    fp="$(ssh-keygen -lf "$key" 2>/dev/null | awk '{print $2}')"
    [[ -n "$fp" ]] || continue
    if ! grep -Fq "$fp" <<< "$loaded"; then
      ssh-add "$key"
    fi
  done
}
_ssh_ensure_keys

[[ -f $HOME/.ssh/authorized_keys ]] && cp ~/.ssh/authorized_keys ~/.ssh/authorized_keys_static && \
chmod 0600 ~/.ssh/authorized_keys_static

[[ -d $HOME/.local/bin ]] && export PATH="$HOME/.local/bin:$PATH"

# Shell integrations
## pyenv
if [ "$OS_NAME" = "linuxmint" ] || [ "$OS_NAME" = "cachyos" ] || [ "$OS_NAME" = "macos" ]; then
  # main machine
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"

  if [[ ! "$SHELL" == /nix/store/* ]]; then
    eval "$(pyenv init -)"
  fi
else
  # inside container
  # do nothing
fi

eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"
if [ "$OS_NAME" = "linuxmint" ] || [ "$OS_NAME" = "cachyos" ] || [ "$OS_NAME" = "macos" ]; then
  # main machine
  eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/like_p10k.toml)"
else
  # inside container
  [ -f "$HOME/.config/ohmyposh/spaceship.omp.json" ] || curl -o "$HOME/.config/ohmyposh/spaceship.omp.json" "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/refs/heads/main/themes/spaceship.omp.json"
  eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/spaceship.omp.json)"
  eval "$(uv generate-shell-completion zsh)"
fi

## worktrunk
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# Taskfile
eval "$(task --completion zsh)"

# Включаем уникальность путей один раз для всего .zshrc
export -U PATH

# # поиск причины мендленной работы
# zprof

# Claude Code sets CLAUDECODE=1 and builds its shell from this file: give it
# plain tools, since icons, colours and prompts break the output it parses.
if [[ -n $CLAUDECODE ]]; then
    unalias ls la las cat rm diff 2>/dev/null
fi


# nldung self-update: UPDATE_RSYNC_TARGET and friends
[ -f "/home/anton/.config/nldung/updates.env" ] && { set -a; . "/home/anton/.config/nldung/updates.env"; set +a; }
