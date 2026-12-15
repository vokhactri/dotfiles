# dotfiles

My config files, managed with [chezmoi](https://www.chezmoi.io). They cover Zsh, Git, Starship, Micro, Fastfetch, mpv, npm, Ghostty and Helium.

The repo root is chezmoi's source directory. chezmoi skips `.git` and `.gitignore` because their names start with a dot, and `.chezmoiignore` keeps this README out of `$HOME`.

## Profiles

`chezmoi init` sorts each machine into one of two profiles:

- `desktop` for macOS and for Linux machines with a graphical session installed
- `headless` for everything else

A headless machine skips Ghostty, mpv, the Fastfetch config and the Brewfile. Helium's flags file, which turns on VA-API video decode and encode, only goes on Linux desktops. The rules live in `.chezmoiignore`.

Detection is in `.chezmoi.toml.tmpl`. If it guesses wrong, change `profile` in `~/.config/chezmoi/chezmoi.toml` and run `chezmoi apply`. Later runs of `chezmoi init` keep the value you set.

## Installation

### macOS

```sh
brew install chezmoi
chezmoi init --apply vokhactri/dotfiles
```

### Debian or Ubuntu

Zsh and Git come from apt. The chezmoi installer needs no root and puts the binary in `~/.local/bin`:

```sh
sudo apt install zsh git
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply vokhactri/dotfiles
chsh -s "$(command -v zsh)"
```

For a throwaway box, `--one-shot` in place of `--apply` writes the files and then deletes chezmoi's copy of the repo and its config.

## Brewfile

On desktops, `.chezmoiscripts/run_onchange_after_brew-bundle.sh.tmpl` runs `brew bundle --no-upgrade` against `~/.Brewfile` after each apply that changed the Brewfile. Add a package to `dot_Brewfile` and the next `chezmoi apply` installs it.

If Homebrew isn't installed yet when chezmoi first runs, the script waits for a later apply.

## Day to day

chezmoi copies files into `$HOME`. It doesn't symlink them, so editing `~/.config/zsh/.zshrc` leaves the repo alone. Either edit through chezmoi or copy changes back:

```sh
chezmoi edit ~/.config/zsh/.zshrc   # edit the repo copy, then chezmoi apply
chezmoi re-add                      # pull edits made in $HOME back into the repo
chezmoi diff                        # see what apply would change
chezmoi update                      # git pull, then apply
chezmoi cd                          # open a shell in the repo
```

`~/.config/git/config` comes from a template, so `chezmoi re-add` skips it. Edit `dot_config/git/config.tmpl` instead. The `gh` credential helper only appears on machines that have `gh`.

Machine-specific files stay out of the repo. `~/.config/zshenv.local` and `~/.config/zsh/config/secrets.zsh` load if they exist, and chezmoi leaves them alone.
