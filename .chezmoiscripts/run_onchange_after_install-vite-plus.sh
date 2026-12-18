#!/bin/sh
# Vite+ updates itself with `vp upgrade`.
set -eu
[ -x "${XDG_DATA_HOME:-$HOME/.local/share}/vite-plus/bin/vp" ] && exit 0

installer=$(curl -fsSL https://vite.plus)
# Without VP_SELF_SETUP_NO_MODIFY_PATH, the installer edits ~/.zshenv.
printf '%s\n' "$installer" | VP_NODE_MANAGER=yes VP_SELF_SETUP_NO_MODIFY_PATH=1 bash
