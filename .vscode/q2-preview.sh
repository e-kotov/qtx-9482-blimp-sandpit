#!/usr/bin/env bash
set -euo pipefail

# Leave opening to VS Code; the terminal browser hook opens an external tab in
# Codespaces Web. Keep q2's page query or editor session fragment intact.
port=4200
if [[ -z ${CODESPACE_NAME:-} || -z ${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-} ]]; then
    exec q2 preview paper.qmd --port "$port" --no-browser "$@"
fi

local_url="http://127.0.0.1:$port"
forwarded_url="https://${CODESPACE_NAME}-${port}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
printf '%s\n' 'To open in VS Code, copy the full URL below into Simple Browser: Show.'
q2 preview paper.qmd --port "$port" --no-browser "$@" |
    while IFS= read -r line; do
        case "$line" in
            "  → $local_url"*) printf '  → %s%s\n' "$forwarded_url" "${line#"  → $local_url"}" ;;
            *) printf '%s\n' "$line" ;;
        esac
    done
