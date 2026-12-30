#!/usr/bin/env bash
set -eu
set -o pipefail
set -o errtrace

function uninstall_yamllint() {
    if [[ -n "$(command -v yamllint)" ]]; then
        pipx uninstall yamllint
    fi
}

function main() {
    uninstall_yamllint
}

main
