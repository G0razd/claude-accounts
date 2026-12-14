#!/usr/bin/env bash
set -euo pipefail

source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="${HOME}/.local/bin"

mkdir -p "$bin_dir"
cp "$source_dir/bin/claude-account" "$bin_dir/claude-account"
chmod +x "$bin_dir/claude-account"
echo "installed $bin_dir/claude-account"

case ":$PATH:" in
  *":$bin_dir:"*) ;;
  *)
    profile="${HOME}/.bashrc"
    line='export PATH="$HOME/.local/bin:$PATH"'
    grep -qsF "$line" "$profile" || printf '\n%s\n' "$line" >> "$profile"
    echo "added $bin_dir to PATH in $profile — open a new terminal" ;;
esac

command -v claude >/dev/null 2>&1 || echo "note: 'claude' is not on PATH yet; install Claude Code first (https://claude.com/claude-code)"
command -v openssl >/dev/null 2>&1 || echo "note: 'openssl' is missing; only needed for the optional vault"
echo "next: claude-account add <name> <token>"
