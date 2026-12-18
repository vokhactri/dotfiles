#!/bin/sh
# Install Vite+ (vp, Node.js and the package managers) with its official
# installer. It updates itself with `vp upgrade`, so skip it once vp exists.
set -eu

case "$(uname -s)" in
    Darwin|Linux) ;;
    *) exit 0 ;;
esac

vp="${XDG_DATA_HOME:-$HOME/.local/share}/vite-plus/bin/vp"
if command -v vp >/dev/null 2>&1 || { [ -f "$vp" ] && [ -x "$vp" ]; }; then
    exit 0
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/install-vite-plus.XXXXXXXX")
trap 'rm -rf "$workdir"' EXIT

echo 'Installing Vite+ from https://vite.plus'
curl -qfsSL --proto '=https' --retry 2 --connect-timeout 15 --max-time 120 \
    -o "$workdir/install.sh" https://vite.plus
# VP_NODE_MANAGER skips the prompt. VP_SELF_SETUP_NO_MODIFY_PATH stops the
# installer from editing ~/.zshenv. .zshenv and .zshrc load Vite+ instead.
VP_NODE_MANAGER=yes VP_SELF_SETUP_NO_MODIFY_PATH=1 bash "$workdir/install.sh" </dev/null
