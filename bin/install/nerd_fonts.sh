#!/usr/bin/env bash
set -eu
set -o pipefail
set -o errtrace

NERDFONTS_VERSION_FALLBACK=3.5.1

NERD_FONTS_FOR_INSTALLATION=(
    UbuntuMono
    FiraCode
    JetBrainsMono
)

# ******* Importing utils.sh as a source of common shell functions *******
GITHUB_URL=https://raw.githubusercontent.com/stephenmoloney/localbox/master
UTILS_PATH="$(dirname "${BASH_SOURCE[0]:-}")/../utils.sh"
if [[ -e "${UTILS_PATH}" ]]; then
    source "${UTILS_PATH}"
else
    if [[ -z "$(command -v curl)" ]]; then
        sudo apt update -y -qq
        sudo apt install -y -qq curl
    fi
    echo "Falling back to remote script ${GITHUB_URL}/bin/utils.sh"
    if curl -sIf -o /dev/null ${GITHUB_URL}/bin/utils.sh; then
        source <(curl -s "${GITHUB_URL}/bin/utils.sh")
    else
        echo "${GITHUB_URL}/bin/utils.sh does not exist" >/dev/stderr
        return 1
    fi
fi
# ************************************************************************

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

function install_font() {
    local font="${1}"
    local version="${2}"
    local url="https://github.com/ryanoasis/nerd-fonts/releases/download/v${version}/${font}.tar.xz"
    local archive="${TMP_DIR}/${font}.tar.xz"
    local dest_dir="${TMP_DIR}/${font}"

    echo "Downloading ${font} v${version}..."
    curl -sSLf -o "${archive}" "${url}"

    mkdir -p "${dest_dir}"
    tar -xf "${archive}" -C "${dest_dir}"

    sudo mkdir -p /usr/local/share/fonts/nerd-fonts/"${font}"
    sudo cp "${dest_dir}"/*.ttf /usr/local/share/fonts/nerd-fonts/"${font}"/
    sudo fc-cache -f /usr/local/share/fonts/nerd-fonts/"${font}" >/dev/null
}

function install_nerd_fonts() {
    local version="${1}"

    for font in "${NERD_FONTS_FOR_INSTALLATION[@]}"; do
        install_font "${font}" "${version}"
    done

    echo "Nerd font installations complete"
}

function main() {
    local version="${1:-$NERDFONTS_VERSION_FALLBACK}"

    install_nerd_fonts "${version}"
}

if [[ "$0" == "${BASH_SOURCE[0]:-}" ]]; then
    main "${@}"
fi
