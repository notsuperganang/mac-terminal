# ~/.zshrc (Mac) — managed by mac-terminal, edit in the repo

# ── Startup output (must run before the p10k instant prompt)
if command -v fastfetch >/dev/null && [[ -o interactive && -z "$TMUX" && -z "$SSH_CONNECTION" ]]; then
  fastfetch
fi

# ── Powerlevel10k instant prompt (keep close to the top)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ── Environment
export EDITOR=nvim VISUAL=nvim
typeset -U path # drop duplicate PATH entries
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
path=($HOME/.local/bin $path) # user scripts and CLIs installed with pipx/uv/npm prefix

# ── Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
  git
  sudo              # Esc Esc: prefix the current/last command with sudo
  extract           # x <archive>: unpack any archive type
  copypath          # copypath [file]: copy the absolute path
  copyfile          # copyfile <file>: copy a file's contents
  copybuffer        # Ctrl+O: copy the command line being typed
  dirhistory        # Alt+Left/Right: back/forward through dirs, Alt+Up: parent
  jsontools         # pp_json, is_json, urlencode_json...
  web-search        # google <query>, ddg <query>...
  colored-man-pages
  z
  fzf-tab           # after compinit (omz runs it) and before the two below
  zsh-autosuggestions
  zsh-syntax-highlighting # must stay last
)
source $ZSH/oh-my-zsh.sh

# fzf-tab: Tab opens an fzf menu; previews directories when completing cd/z
zstyle ':completion:*:*:*:*:*' menu no # same pattern as oh-my-zsh's "menu select", or it wins and hides fzf-tab
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':fzf-tab:complete:(cd|z):*' fzf-preview 'lsd -1 --color=always --icon=always $realpath'

# ── History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory
setopt share_history        # commands from one tab are searchable in the others right away
setopt hist_ignore_all_dups # keep only the latest copy of a repeated command
setopt hist_reduce_blanks

# ── Aliases
alias ls='lsd --group-dirs first'
alias ll='ls -Alh'
alias cat='bat'
alias cd..='cd ..'
alias n='nvim'
alias py='python3'
alias ff='clear && fastfetch'

alias gc='git clone '
alias ga='git add .'
alias gcm='git commit -m '
alias gp='git push -u origin HEAD' # push the current branch, not always main

# ── Functions
# port <n> [-k]: show what is listening on TCP port n; -k kills it
port() {
  [[ $1 == <-> ]] || { echo "usage: port <number> [-k]" >&2; return 2; }
  local pids=(${(f)"$(lsof -t -iTCP:$1 -sTCP:LISTEN 2>/dev/null)"})
  if (( ! $#pids )); then
    echo "nothing of yours is listening on :$1 (system services: sudo lsof -i :$1)"
    return 1
  fi
  ps -o pid,user,etime,args -p ${(j:,:)pids}
  [[ $2 == -k ]] && kill $pids && echo "killed: $pids"
}

# ── Machine-specific additions (PATHs, secrets) go here, not in the repo
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# ── Tools
source <(fzf --zsh) # Ctrl+R fuzzy history, Ctrl+T file picker, Alt+C cd

# ── Prompt (run `p10k configure` or edit ~/.p10k.zsh to customize)
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
