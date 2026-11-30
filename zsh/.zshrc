export PATH="$HOME/.npm-global/bin:$PATH"
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [ ! -d "$ZINIT_HOME" ]; then
    mkdir -p "$(dirname $ZINIT_HOME)"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

zinit ice depth=1; zinit light romkatv/powerlevel10k

# --- completions (added to fpath before compinit) ---
zinit light zsh-users/zsh-completions

# initialize completion system (must run before fzf-tab and completion-dependent plugins)
autoload -Uz compinit && compinit
zinit cdreplay -q

# --- fzf keybindings + completion (Ctrl-R history, Ctrl-T files, Alt-C cd) ---
# Sourced BEFORE fzf-tab so fzf-tab keeps ownership of the Tab key.
source <(fzf --zsh)

# --- fzf-tab: fuzzy Tab-completion menu ---
# Load after compinit + fzf, and before widget-wrapping plugins.
zinit light Aloxaf/fzf-tab

# widget-wrapping plugins last; syntax-highlighting must be the very last plugin.
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting

# --- zsh history configuration ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS INC_APPEND_HISTORY EXTENDED_HISTORY
# zsh's `history` only shows the last 16 events by default; show the full log like bash.
alias history='history 1'

alias ws='cd ~/OneDrive/workspace/'
alias gd='cd "$HOME/Google Drive/My Drive"'

# Machine-specific / private config (SSH aliases, secrets, etc.).
# Kept out of version control — see ~/.zshrc.local (not committed to this repo).
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# eza only in shells with a controlling terminal. Agent shells (Claude Code) run `ls` with no
# terminal, and eza hung there for over an hour; they get plain ls instead. Test $TTY, not
# `-t 1`: Powerlevel10k instant prompt redirects stdout while .zshrc loads, so `-t 1` is false.
if [[ -n $TTY ]]; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lha --git'
  alias la='eza -lha --git'
  alias lt='eza --tree --level=2'
fi

ql() {
    qlmanage -p "$@" >& /dev/null &
}




timedate() {
    time && date
}

sc() {
  source "$HOME/.zshrc" && echo "Reloaded ~/.zshrc"
}

brewu() {
    brew update && brew upgrade --greedy-auto-updates -y
}

# Debian/Ubuntu only — skipped on macOS.
if command -v apt-get >/dev/null 2>&1; then
    syu() {
        sudo apt update && sudo apt upgrade -y
    }
fi

unnote() {
    killall NotificationCenter
}

# Save a CloudKit user token to the keychain, replacing any existing one.
# Usage: cktoken <token>   — or run with no arguments to use the clipboard.
cktoken() {
  local token="$*"
  [[ -z "$token" ]] && token="$(pbpaste)"

  # Copied tokens often carry a trailing newline or stray spaces.
  token="${token//[[:space:]]/}"

  if [[ -z "$token" ]]; then
    echo "Usage: cktoken <token>"
    echo "       cktoken            # reads the token from the clipboard"
    return 1
  fi

  xcrun cktool save-token --type user --force "$token" || return 1
  echo "Saved CloudKit user token (${#token} chars) to the keychain"
}


# tentenbits helpers
newblog() {
  if [[ -z "$1" ]]; then
    echo "Usage: newblog <slug>"
    echo "Example: newblog my-trip-to-tokyo"
    return 1
  fi
  local root="$HOME/code/web/tentenbits"
  local target="$root/src/content/blog/$1"
  if [[ -d "$target" ]]; then
    echo "Error: $target already exists"
    return 1
  fi
  mkdir -p "$target"
  cp "$root/src/content/templates/blog-post.md" "$target/index.md"
  echo "Created blog post at src/content/blog/$1/"
  cd "$target"
}

newgallery() {
  if [[ -z "$1" ]]; then
    echo "Usage: newgallery <slug>"
    echo "Example: newgallery disney-springs-march-2026"
    return 1
  fi
  local root="$HOME/code/web/tentenbits"
  local target="$root/src/content/gallery/$1"
  if [[ -d "$target" ]]; then
    echo "Error: $target already exists"
    return 1
  fi
  mkdir -p "$target"
  cp "$root/src/content/templates/gallery.md" "$target/index.md"
  echo "Created gallery at src/content/gallery/$1/"
  cd "$target"
}

contentfarm() {
  if [[ -z "$*" ]]; then
    echo "Usage: contentfarm <commit message>"
    echo "Example: contentfarm fixed my hawaii blog"
    return 1
  fi
  local root="$HOME/code/web/tentenbits"
  cd "$root" || { echo "Error: can't cd to $root"; return 1; }
  git add -A
  git commit -m "$*" || { echo "Nothing to commit"; return 0; }
  git push && echo "Pushed to remote"
}

if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init -)"
fi

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"
export PATH=$PATH:$HOME/.local/opt/go/bin
export PATH=$PATH:$HOME/go/bin
export XDG_CONFIG_HOME="$HOME/.config"


# Added by Antigravity
export PATH="/Users/sam/.antigravity/antigravity/bin:$PATH"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Add one or more comma-separated grocery items to the "Groceries" list in Reminders
rag() {
  local list="Groceries"
  local input item

  # Combine all args into one string (so rag "Green Peppers, Onions" works too)
  input="$*"

  # Split on commas
  local -a items
  items=("${(@s:,:)input}")

  for item in "${items[@]}"; do
    # Trim leading/trailing whitespace
    item="${item#"${item%%[![:space:]]*}"}"
    item="${item%"${item##*[![:space:]]}"}"

    # Skip empty entries (e.g., trailing comma)
    [[ -z "$item" ]] && continue

    reminders add "$list" "$item"
  done
}

mkspritesheet() {
  local files=()
  for f in [0-9]*.png; do
    [[ -f "$f" ]] || continue
    files+=("$f")
  done

  if (( ${#files[@]} == 0 )); then
    echo "No numbered PNG files (1xxx.png, 2xxx.png, ...) found in current directory"
    return 1
  fi

  # Sort numerically by leading digits
  files=($(printf '%s\n' "${files[@]}" | sort -n))

  # Validate each file is 128x128 RGBA
  for f in "${files[@]}"; do
    local info
    info=$(python3 -c "
from PIL import Image
img = Image.open('$f')
print(f'{img.size[0]} {img.size[1]} {img.mode}')
" 2>/dev/null)
    if [[ -z "$info" ]]; then
      echo "Error: could not read $f (is Pillow installed?)"
      return 1
    fi
    local w h mode
    read w h mode <<< "$info"
    if [[ "$w" != "128" || "$h" != "128" ]]; then
      echo "Error: $f is ${w}x${h}, expected 128x128"
      return 1
    fi
    if [[ "$mode" != "RGBA" ]]; then
      echo "Error: $f mode is $mode, expected RGBA (transparency)"
      return 1
    fi
  done

  local foldername="${PWD##*/}"
  local outfile="${foldername}_spritesheet.png"
  local count=${#files[@]}
  local filelist=$(printf '"%s",' "${files[@]}")
  filelist="[${filelist%,}]"

  python3 -c "
from PIL import Image
files = $filelist
n = len(files)
gap = 1
width = n * 128 + (n - 1) * gap
canvas = Image.new('RGBA', (width, 128), (0, 0, 0, 0))
for i, f in enumerate(files):
    img = Image.open(f)
    canvas.paste(img, (i * (128 + gap), 0), img)
canvas.save('$outfile')
print(f'Created $outfile ({width}x128) from {n} sprites')
"
}

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/sam/Downloads/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/sam/Downloads/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/sam/Downloads/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/sam/Downloads/google-cloud-sdk/completion.zsh.inc'; fi


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# Jump to a project under ~/code by name or part of one, from anywhere.
# Exact name or a single match jumps; several matches (or no argument) open an fzf picker.
cdp() {
  local root="$HOME/code" query="${1:l}" d pick
  local -a dirs matches
  dirs=("$root"/(apple|web|games|bots|tools)/*(/N))
  for d in "${dirs[@]}"; do
    [[ -n "$query" && "${d:t:l}" == "$query" ]] && { cd "$d"; return; }
    [[ "${d:t:l}" == *"$query"* ]] && matches+=("$d")
  done
  case ${#matches} in
    0) echo "cdp: no project matches '$1'" >&2; return 1 ;;
    1) cd "$matches[1]" ;;
    *) pick=$(printf '%s\n' "${matches[@]#$root/}" | fzf --height=40% --reverse) || return
       cd "$root/$pick" ;;
  esac
}
_cdp() { compadd -- "$HOME"/code/(apple|web|games|bots|tools)/*(/N:t) }
compdef _cdp cdp
