# Claude Accounts Manager

Run [Claude Code](https://claude.com/claude-code) as a **named account** (`claude-work`, `claude-personal`, …) next to your normal login, so two or more Claude accounts can live on one machine without logging in and out. Tested in Git Bash on Windows, on Linux and in WSL.

> **Tokens are personal.** Use the token of **your own** Claude account, made by you with `claude setup-token`. Never use someone else's token, never share yours, never paste one into chat, a ticket or a commit. This repo contains no token and must never get one.

## What you get

- `claude-account` — the tool: `add`, `list`, `run`, and an optional encrypted vault (`seal` / `unseal`).
- `claude-<name>` — one shim per account you add. `claude-work` starts Claude Code with the `work` token; plain `claude` keeps your normal login.

A shim passes `--dangerously-skip-permissions` by default, because it is meant for unattended runs in a sandbox or throwaway checkout. Add `--ask-permissions` to get Claude's normal permission prompts back: `claude-work --ask-permissions`.

## Requirements

- Claude Code installed, with `claude` on your PATH.
- bash: Git Bash on Windows ([Git for Windows](https://git-scm.com/download/win)), WSL, or any Linux/macOS shell.
- `openssl`, only if you use the vault (Git Bash and most Linux systems have it).

## 1. Install

Clone this repository (`<repo-url>` is its clone URL), then Linux, macOS, WSL or Git Bash:

```bash
git clone <repo-url> ~/claude-accounts
cd ~/claude-accounts
./install.sh
```

Windows PowerShell (needs Git for Windows; also puts `~\.local\bin` on your user PATH):

```powershell
git clone <repo-url> $HOME\claude-accounts
cd $HOME\claude-accounts
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Open a **new terminal** afterwards so the PATH change applies. Check: `claude-account list` prints nothing yet and no error.

## 2. Get your own token

In a terminal where `claude` works, signed in to **your** Claude account for this slot:

```bash
claude setup-token
```

It opens the browser, you approve, and it prints a long OAuth token. Copy it; it is shown once. Repeat with each account you want to add, signed in to that account.

## 3. Add an account

On Windows run this in **Git Bash** (the tool is a bash script):

```bash
claude-account add work <your-token>
```

This saves the token to `~/.claude/secrets/work-oauth-token` (owner-only permissions) and creates the `claude-work` shim (plus `claude-work.cmd` on Windows, so it also works from PowerShell and cmd).

The token is on your command line once, so it lands in your shell history. To avoid that, start the command with a space (bash skips it when `HISTCONTROL=ignorespace`), or write the file yourself: put the token on one line in `~/.claude/secrets/work-oauth-token`.

Names are lowercase letters, digits and dashes, starting with a letter (not `main` or `account`).

## 4. Run it

```bash
claude-work                  # interactive session as the work account
claude-work -p "hello"       # any claude arguments pass through
claude-account run work      # same thing without the shim
```

See which token is used without starting Claude: `claude-account run work --which-token` prints the source and the last six characters.

Token lookup order for `<name>`: `--token <tok>`, then the environment variable `CLAUDE_<NAME>_OAUTH_TOKEN` (`CLAUDE_WORK_OAUTH_TOKEN`), then `~/.claude/secrets/<name>-oauth-token`.

## Several accounts

Repeat step 3 with another name: `claude-account add personal <token>`, then `claude-personal`. `claude-account list` shows every account that has a token on this machine.

## Optional: the vault

A vault is one encrypted file holding all your tokens, so another machine of yours can restore them. It is off unless you set `CLAUDE_VAULT_FILE`.

```bash
export CLAUDE_VAULT_FILE=~/claude-tokens.enc      # where the file lives
export CLAUDE_VAULT_PASSWORD='something long'     # or put it in ~/.claude/secrets/vault-password
claude-account seal      # encrypt every token into the file (add does this too once the variable is set)
claude-account unseal    # on a new machine: restore every token and recreate the shims
```

AES-256-CBC with a PBKDF2-SHA256 key (600000 iterations). Without `CLAUDE_VAULT_PASSWORD` or the password file you are asked for the password. Keep the vault file and its password out of git unless the repository is private and the password is stored elsewhere. This repo's `.gitignore` already excludes `*.enc`, `secrets/` and `vault-password`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `claude-work: command not found` | Open a new terminal; check `~/.local/bin` is on PATH (`echo $PATH`). Re-run the installer. |
| `claude-work: no token. Add one with: …` | Run `claude-account add work <token>`; check `claude-account list`. |
| `claude: command not found` inside the shim | Claude Code is not on PATH for bash; install it or add its folder to PATH in `~/.bashrc`. |
| PowerShell says `claude-account` is not recognised | It is a bash script: use Git Bash, or call a shim (`claude-work`), which has a `.cmd` twin. |
| The `.cmd` shim says bash is not found | Git for Windows is missing or in a custom folder; install it to the default location. |
| `claude-account: no vault configured` | Set `CLAUDE_VAULT_FILE`; the vault is optional, ignore `seal` and `unseal` if you do not want one. |
| `wrong password or damaged vault` | The password differs from the one used for `seal`. |
| Claude asks you to log in | The token is wrong or expired. Run `claude setup-token` again and `claude-account add work <new-token>`. |
| Which token is it using? | `claude-account run work --which-token`. |

## Test

```bash
bash test/run.sh
```

Runs in a throw-away `HOME` with a stub `claude`; it never touches your real tokens.

## Contributing

No token, vault, password or `.env` is ever committed. Run a secret scan (for example `gitleaks detect`) before you push.

## License

MIT, see [LICENSE](LICENSE).
