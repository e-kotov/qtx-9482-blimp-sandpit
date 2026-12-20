#!/usr/bin/env bash
set -euo pipefail

extension_id='e-kotov.q2-sandbox-preview'
version='0.1.0'
sha256='e826fc13ec5f52ac86e82afc4789b1d52fb621eb3e8abf2584bce8da424cd0ea'

# Codespaces runs postAttachCommand in the connected editor's terminal,
# where code talks to the remote extension host rather than the build image.
if ! command -v code >/dev/null; then
    printf '%s\n' 'Q2 preview setup: open a VS Code terminal and run bash .devcontainer/install-q2-preview.sh.' >&2
    exit 1
fi

is_installed() {
    local extensions
    extensions=$(code --list-extensions) || return 2
    grep -Fxi "$extension_id" <<< "$extensions" >/dev/null
}

status=0
is_installed || status=$?
case "$status" in
    0) exit 0 ;; # Keep an existing installation, including a newer version.
    1) ;;
    *) printf '%s\n' 'Q2 preview setup: could not list VS Code extensions.' >&2; exit 1 ;;
esac

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
vsix="$scratch/q2-sandbox-preview-$version.vsix"
curl --fail --silent --show-error --location --retry 2 --max-time 60 \
    "https://github.com/e-kotov/qtx-9482-blimp-sandpit/releases/download/q2-preview-v$version/${vsix##*/}" \
    --output "$vsix"
actual=$(sha256sum "$vsix")
if [[ ${actual%% *} != "$sha256" ]]; then
    printf '%s\n' 'Q2 preview setup: the VSIX checksum did not match; nothing was installed.' >&2
    exit 1
fi
code --install-extension "$vsix"
if ! is_installed; then
    printf '%s\n' 'Q2 preview setup: the extension did not appear in the VS Code extension list.' >&2
    exit 1
fi
printf '%s\n' 'Ready: Q2 Sandbox: Start Live Preview (Command Palette).'
