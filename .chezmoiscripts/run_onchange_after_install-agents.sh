#!/bin/sh
set -eu

os=$(uname -s)
case "$os" in
    Darwin|Linux) ;;
    *) exit 0 ;;
esac

bin="$HOME/.local/bin"
opencode="$HOME/.opencode/bin/opencode"
# The shell that started chezmoi may not have read the new .zshenv yet.
case ":$PATH:" in
    *":$bin:"*) ;;
    *) export PATH="$bin:$PATH" ;;
esac

fail() {
    printf 'install-agents: %s\n' "$1" >&2
    exit 1
}

executable() {
    [ -f "$1" ] && [ -x "$1" ]
}

require_free_path() {
    if [ -e "$1" ] || [ -L "$1" ]; then
        fail "$1 already exists. Inspect it before retrying."
    fi
}

installed() {
    command -v "$1" >/dev/null 2>&1 && return 0
    # Noninteractive shells may omit Homebrew from PATH.
    for prefix in "${HOMEBREW_PREFIX:-}" /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
        [ -n "$prefix" ] || continue
        executable "$prefix/bin/$1" && return 0
    done
    return 1
}

workdir=$(mktemp -d "${TMPDIR:-/tmp}/install-agents.XXXXXXXX")
trap 'rm -rf "$workdir"' EXIT

install_agent() {
    target=$1 url=$2 interpreter=$3
    name=${target##*/}
    installer="$workdir/$name.sh"
    shift 3
    require_free_path "$target"

    printf 'Installing %s from %s\n' "$name" "$url"
    curl -qfsSL --proto '=https' --retry 2 --connect-timeout 15 --max-time 120 \
        -o "$installer" "$url" || fail "curl could not download the $name installer from $url."
    [ -s "$installer" ] || fail "The $name installer is empty."
    "$interpreter" "$installer" "$@" </dev/null || fail "The $name installer failed."
    executable "$target" || fail "The $name installer did not create an executable at $target."
}

mkdir -p "$bin"
if ! installed codex; then
    # On macOS, Codex replaces its helper symlink on reinstall.
    helper="$bin/codex-code-mode-host"
    helper_target="${CODEX_HOME:-$HOME/.codex}/packages/standalone/current/bin/codex-code-mode-host"
    if [ "$os" = Darwin ] && [ "$(readlink "$helper" 2>/dev/null || true)" != "$helper_target" ]; then
        require_free_path "$helper"
    fi
    CODEX_NON_INTERACTIVE=1 CODEX_INSTALL_DIR="$bin" \
        install_agent "$bin/codex" https://chatgpt.com/codex/install.sh sh
fi

if ! installed claude; then
    install_agent "$bin/claude" https://claude.ai/install.sh bash
fi

if ! installed opencode && ! executable "$opencode"; then
    require_free_path "$bin/opencode"
    # The OpenCode 2 installer deletes these launchers.
    for shim in opencode2 opencode2.exe opencode2.cmd; do
        require_free_path "$HOME/.opencode/bin/$shim"
    done
    VERSION='' SHELL="${SHELL:-/bin/sh}" \
        install_agent "$opencode" https://opencode.ai/v2/install bash --no-modify-path
fi
# T3 Code follows this symlink to identify the native OpenCode install.
if executable "$opencode" && ! executable "$bin/opencode"; then
    require_free_path "$bin/opencode"
    ln -s "$opencode" "$bin/opencode"
fi

if ! installed agy; then
    # The installer calls `agy install` even with --dir. Give it a temporary
    # home so it leaves the user's shell profiles alone.
    mkdir "$workdir/home"
    HOME="$workdir/home" ZDOTDIR="$workdir/home" XDG_CONFIG_HOME="$workdir/home/.config" \
        install_agent "$bin/agy" https://antigravity.google/cli/install.sh bash --dir "$bin"
fi
