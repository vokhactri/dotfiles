# dotfiles

My config files, managed with [chezmoi](https://www.chezmoi.io). They cover Zsh, Git, Starship, Micro, Fastfetch, mpv, npm, Ghostty, Helium and Claude Code.

The repo root is chezmoi's source directory. chezmoi skips `.git` and `.gitignore` because their names start with a dot, and `.chezmoiignore` keeps this README out of `$HOME`.

## Profiles

`chezmoi init` sorts each machine into one of two profiles:

- `desktop` for macOS and for Linux machines with a graphical session installed
- `headless` for everything else

A headless machine skips Ghostty, mpv, the Fastfetch config, gh and the agent CLIs. Helium's flags file, which turns on VA-API video decode and encode, only goes on Linux desktops. The rules live in `.chezmoiignore`.

Detection is in `.chezmoi.toml.tmpl`. If it guesses wrong, change `profile` in `~/.config/chezmoi/chezmoi.toml` and run `chezmoi apply`. Later runs of `chezmoi init` keep the value you set.

## Installation

The repo needs chezmoi 2.70.0 or later. `.chezmoiversion` makes older versions stop with an error instead of applying the files wrong.

Each tool comes from one place:

- The system package manager installs Zsh and Git. On macOS, Homebrew also installs chezmoi and the apps in the [Brewfile](#brewfile).
- chezmoi downloads the command line tools from their GitHub releases. See [Command line tools](#command-line-tools).
- Install scripts run the official installers for tools that update themselves. See [Agent CLIs](#agent-clis) and [Vite+](#vite).
- Zinit installs the Zsh plugins when Zsh first starts.

### macOS

```sh
brew install chezmoi
chezmoi init --apply vokhactri/dotfiles
```

### Debian or Ubuntu

Only the apt command needs sudo. The chezmoi installer puts the binary in `~/.local/bin`.

```sh
sudo apt install zsh git bash curl ca-certificates tar gzip
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply vokhactri/dotfiles
chsh -s "$(command -v zsh)"
```

For a throwaway box, `--one-shot` in place of `--apply` writes the files and then deletes chezmoi's copy of the repo and its config.

## Command line tools

`.chezmoiexternal.toml.tmpl` downloads lsd, micro, bat, fastfetch, zoxide, starship, fzf and, on desktops, gh from their GitHub releases into `~/.local/bin` on macOS and Linux (amd64 and arm64). Their Zsh completions go in `~/.local/share/zsh/site-functions`. chezmoi installs them during `chezmoi apply`, so noninteractive shells like `zsh -c` have them on a fresh machine. Linux gets musl or static builds where a project ships them. The Linux build of Fastfetch needs glibc 2.34 or later.

Each apply looks up the latest release of each tool with the GitHub API. chezmoi caches the answers for 24 hours and downloads a newer release at most once a week. GitHub allows 60 unauthenticated API calls an hour, and an uncached apply uses 8. Set `CHEZMOI_GITHUB_ACCESS_TOKEN` to raise the limit. To update the tools now, clear the cache and download them again:

```sh
chezmoi state delete-bucket --bucket=gitHubLatestReleaseState
chezmoi apply --refresh-externals
```

`.zshrc` caches the init scripts of starship, fzf and zoxide, and the completions of starship and gh, in `~/.cache/zsh`. It rebuilds a cache file when its tool is newer than the file.

## Agent CLIs

Desktops use [install-agents](.chezmoiscripts/run_onchange_after_install-agents.sh) on macOS and Linux. On the first apply, the script checks `PATH` and Homebrew's `bin` directory for each CLI. It runs the official installers for missing CLIs without sudo. Sign in when you first use each CLI.

The installers need HTTPS access, curl, Bash, tar and gzip. They check downloads with `shasum` on macOS or `sha256sum` and `sha512sum` on Linux.

Start a new shell after the first apply. `~/.zshenv` adds `~/.local/bin` to `PATH` even for noninteractive Zsh commands over SSH. The script gives `agy install` a temporary home directory so Antigravity leaves your shell profiles alone.

### Updates

In T3 Code, choose **Use existing CLI**. You can update native installs in T3 Code or run the commands below. For Homebrew installs, run `brew upgrade <package>`.

| CLI | Command path | Update command |
| --- | --- | --- |
| [Codex](https://chatgpt.com/codex/install.sh) | `~/.local/bin/codex` | `codex update` |
| [Claude Code](https://claude.ai/install.sh) | `~/.local/bin/claude` | `claude update` |
| [OpenCode 2](https://opencode.ai/v2/install) | `~/.local/bin/opencode` | `opencode upgrade --method curl` |
| [Antigravity](https://antigravity.google/cli/install.sh) | `~/.local/bin/agy` | `agy update` |

T3 Code recognizes the native OpenCode install by following the symlink at `~/.local/bin/opencode` to `~/.opencode/bin/opencode`.

### Claude Code settings

Claude Code writes `~/.claude/settings.json` itself, so [the template](dot_claude/modify_private_settings.json) only sets `attribution` to drop its byline from commits and PRs.

### Retries and reinstalls

If an installer fails, fix the reported error and run `chezmoi apply` again. The script won't overwrite existing files or symlinks.

After a successful install, chezmoi skips the script until it changes. Run it directly to reinstall a CLI or restore the OpenCode symlink.

```sh
sh "$(chezmoi source-path)/.chezmoiscripts/run_onchange_after_install-agents.sh"
```

If you removed the OpenCode binary, check for a broken `~/.local/bin/opencode` symlink and a leftover `~/.opencode/bin/opencode2` launcher. Move any conflicting files aside before you retry.

## Vite+

[install-vite-plus](.chezmoiscripts/run_onchange_after_install-vite-plus.sh) runs the [official installer](https://vite.plus) when `vp` is missing. Vite+ provides `vp`, Node.js and the package managers, and updates itself with `vp upgrade`.

The script sets `VP_SELF_SETUP_NO_MODIFY_PATH=1`, so the installer leaves your shell profiles alone. Instead, `~/.zshenv` adds `~/.local/share/vite-plus/bin` to `PATH`, so `node` and `npm` work in noninteractive shells too. `.zshrc` loads `~/.config/vite-plus/env` for the `vp env use` wrapper and completion.

## Brewfile

The Brewfile is for macOS only. `.chezmoiscripts/run_onchange_after_brew-bundle.sh.tmpl` runs `brew bundle --no-upgrade` against `~/.Brewfile` after each apply that changed the Brewfile. Add a package to `dot_Brewfile` and the next `chezmoi apply` installs it. Command line tools that Linux needs too belong in [Command line tools](#command-line-tools) instead.

If Homebrew isn't installed yet when chezmoi first runs, the script waits for a later apply.

## Font

Ghostty and Fastfetch use JetBrainsMono Nerd Font. On macOS, the Brewfile installs it. On Linux, install it with the system package manager.

## Day to day

chezmoi copies files into `$HOME`. It doesn't symlink them, so editing `~/.config/zsh/.zshrc` leaves the repo alone. Either edit through chezmoi or copy changes back:

```sh
chezmoi edit ~/.config/zsh/.zshrc   # edit the repo copy, then chezmoi apply
chezmoi re-add                      # pull edits made in $HOME back into the repo
chezmoi diff                        # see what apply would change
chezmoi update                      # git pull, then apply
chezmoi cd                          # open a shell in the repo
```

`~/.config/git/config` comes from a template, so `chezmoi re-add` skips it. Edit `dot_config/git/config.tmpl` instead. On desktops, Git uses `~/.local/bin/gh` as the credential helper for GitHub. The template adds it even on the first apply, before chezmoi has downloaded gh. Elsewhere, the helper only appears on machines that have `gh`.

Machine-specific files stay out of the repo. `~/.config/zsh/zshenv.local` and `~/.config/git/config.local` load if they exist, and chezmoi leaves them alone. Put credential helpers for private Git hosts in `config.local`. Avoid `~/.gitconfig`: once it exists, `git config --global` stops reading `~/.config/git/config`.

`.zshrc` loads every `*.zsh` file in `~/.config/zsh/config`, so chezmoi manages that folder as an exact directory: `chezmoi apply` deletes any file in it that isn't in the repo. Put machine-specific shell code in `zshenv.local` instead.
