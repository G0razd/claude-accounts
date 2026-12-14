#!/usr/bin/env bash
set -u

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
tool="${CLAUDE_ACCOUNT_UNDER_TEST:-$repo/bin/claude-account}"
mkdir -p "$HOME/.local/bin" "$HOME/stub"
cp "$tool" "$HOME/.local/bin/claude-account"
chmod +x "$HOME/.local/bin/claude-account"
printf '#!/usr/bin/env bash\necho "claude-stub token=$CLAUDE_CODE_OAUTH_TOKEN args=$*"\n' > "$HOME/stub/claude"
chmod +x "$HOME/stub/claude"
export PATH="$HOME/stub:$HOME/.local/bin:$PATH"
unset CLAUDE_VAULT_FILE CLAUDE_VAULT_PASSWORD CLAUDE_TESTER_OAUTH_TOKEN

pass=0
fail=0
check() {
  if [ "$2" = "$3" ]; then pass=$((pass + 1)); echo "ok   $1"; else fail=$((fail + 1)); echo "FAIL $1: expected [$3] got [$2]"; fi
}
contains() {
  case "$2" in *"$3"*) pass=$((pass + 1)); echo "ok   $1" ;; *) fail=$((fail + 1)); echo "FAIL $1: [$2] lacks [$3]" ;; esac
}

token_a="FAKETOKENAAAAAA111111"
token_b="FAKETOKENBBBBBB222222"

claude-account add tester "$token_a" >/dev/null
check "add writes the token file" "$(cat "$HOME/.claude/secrets/tester-oauth-token")" "$token_a"
check "add creates the shim" "$([ -x "$HOME/.local/bin/claude-tester" ] && echo yes)" "yes"
check "list shows the account" "$(claude-account list)" "tester"

out=$(claude-account add Bad_Name x 2>&1); status=$?
check "invalid name is refused" "$status" "1"
contains "invalid name says why" "$out" "not a valid account name"

contains "which-token names the file source" "$(claude-account run tester --which-token)" "token source: file"
contains "which-token shows only the last 6" "$(claude-account run tester --which-token)" "(…111111)"

contains "env var beats the file" "$(CLAUDE_TESTER_OAUTH_TOKEN="$token_b" claude-account run tester --which-token)" "env CLAUDE_TESTER_OAUTH_TOKEN"

out=$(claude-tester hello)
contains "shim passes the token to claude" "$out" "token=$token_a"
contains "shim skips permissions by default" "$out" "--dangerously-skip-permissions hello"
contains "--ask-permissions drops the skip flag" "$(claude-tester --ask-permissions hello)" "args=hello"

out=$(claude-account run nobody 2>&1); status=$?
check "missing token is refused" "$status" "1"
contains "missing token says how to add" "$out" "claude-account add nobody"

out=$(claude-account seal 2>&1); status=$?
check "seal without a vault is refused" "$status" "1"
contains "seal without a vault says what to set" "$out" "CLAUDE_VAULT_FILE"

export CLAUDE_VAULT_FILE="$HOME/vault/tokens.enc"
export CLAUDE_VAULT_PASSWORD="correct horse"
claude-account add second "$token_b" >/dev/null
check "add re-seals when a vault is set" "$([ -s "$CLAUDE_VAULT_FILE" ] && echo yes)" "yes"
check "the vault holds no plain token" "$(grep -c FAKETOKEN "$CLAUDE_VAULT_FILE")" "0"

rm -f "$HOME"/.claude/secrets/*-oauth-token "$HOME/.local/bin/claude-tester" "$HOME/.local/bin/claude-second"
check "tokens are gone before unseal" "$(claude-account list)" ""
claude-account unseal >/dev/null
check "unseal restores the first token" "$(cat "$HOME/.claude/secrets/tester-oauth-token")" "$token_a"
check "unseal restores the second token" "$(cat "$HOME/.claude/secrets/second-oauth-token")" "$token_b"
check "unseal recreates the shim" "$([ -x "$HOME/.local/bin/claude-second" ] && echo yes)" "yes"

out=$(CLAUDE_VAULT_PASSWORD="wrong" claude-account unseal 2>&1); status=$?
check "wrong vault password is refused" "$status" "1"
contains "wrong vault password says so" "$out" "wrong password"

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
