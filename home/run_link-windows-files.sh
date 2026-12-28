#!/usr/bin/env bash
# Windows-only (Git Bash): link the chezmoi-managed VS Code and Windows Terminal files into
# their real locations (%APPDATA%\Code\User, the Windows Terminal LocalState folder), which
# live outside $HOME and so can't be managed by chezmoi directly.
#
# Bash replacement for the former run_link-*.ps1 scripts: some managed Windows laptops block
# PowerShell scripts, Git Bash is allowed. Needs `[interpreters.sh] command = "bash"` in the
# chezmoi config (see .chezmoi.toml.tmpl).
#
# Plain run_ script (not run_onchange_): it runs on every `chezmoi apply` on purpose.
#   1. Hard link (no privilege needed on NTFS, same drive): both names are the same file,
#      so edits on either side are instant and `chezmoi diff` just works.
#   2. Plain copy if hard linking fails: the most recently modified side wins and is copied
#      onto the other, so an edit made directly in VS Code is pulled back into the repo.
set -u

sync_file() {
  local src=$1 dst=$2
  if [ ! -f "$src" ]; then
    echo "skip: $src not found" >&2
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ]; then
    # already a hard link to the same file: nothing to do
    [ "$dst" -ef "$src" ] && return 0
    [ "$dst" -nt "$src" ] && cp -f "$dst" "$src"
    rm -f "$dst"
  fi
  ln "$src" "$dst" 2>/dev/null && return 0
  cp -f "$src" "$dst"
}

if ! command -v cygpath >/dev/null 2>&1; then
  echo "cygpath not found: this script is meant for Git Bash on Windows" >&2
  exit 0
fi

source_dir="$HOME/.config/vscode-dotfiles"
code_user="$(cygpath -u "$APPDATA")/Code/User"

sync_file "$source_dir/settings.json" "$code_user/settings.json"
sync_file "$source_dir/keybindings.json" "$code_user/keybindings.json"
sync_file "$source_dir/vscode-headings.css" "$code_user/vscode-headings.css"
sync_file "$source_dir/snippets.json" "$code_user/snippets/snippets.json"

# the Windows Terminal package folder embeds a hash that can change between installs/channels
wt_package=$(ls -d "$(cygpath -u "$LOCALAPPDATA")"/Packages/Microsoft.WindowsTerminal_* 2>/dev/null | head -n 1)
if [ -n "$wt_package" ]; then
  sync_file "$HOME/.config/windows-terminal/settings.json" "$wt_package/LocalState/settings.json"
else
  echo "Windows Terminal package folder not found, skipping settings link." >&2
fi
