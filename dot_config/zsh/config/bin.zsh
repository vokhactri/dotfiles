#!/usr/bin/env zsh

local brew_prefix="${HOMEBREW_PREFIX:-}"
# `brew --prefix` costs ~12 ms because it runs Ruby. Check the standard
# Apple Silicon location first, then fall back for anything else.
if [[ -z "$brew_prefix" ]]; then
    [[ -x /opt/homebrew/bin/brew ]] && brew_prefix=/opt/homebrew
fi
if [[ -z "$brew_prefix" ]] && command -v brew >/dev/null 2>&1; then
    brew_prefix="$(brew --prefix 2>/dev/null)"
fi

if [[ -n "$brew_prefix" ]]; then
    gnu_tools=(
        "coreutils"
        "findutils"
        "gnu-tar"
        "gnu-sed"
        "gawk"
        "gnu-indent"
        "grep"
    )

    if [[ -n "$XDG_BIN_HOME" ]] && mkdir -p "$XDG_BIN_HOME"; then
        for tool in $gnu_tools; do
            gnubin="$brew_prefix/opt/$tool/libexec/gnubin"
            if [[ -d "$gnubin" ]]; then
                for bin in "$gnubin"/*(N); do
                    target="$XDG_BIN_HOME/${bin:t}"
                    [[ "$target" -ef "$bin" ]] || ln -sf "$bin" "$target"
                done
            fi
        done
    fi

    if [[ -d "$brew_prefix/opt/gnu-getopt/bin" ]]; then
        path=("$brew_prefix/opt/gnu-getopt/bin" "${path[@]}")
    fi
fi

# Kiri on macOS ships the `docker` and `kiri` commands in this folder.
if [[ -d "$HOME/.kiri/bin" ]]; then
    path+=("$HOME/.kiri/bin")
fi
