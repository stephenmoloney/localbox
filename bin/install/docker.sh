#!/usr/bin/env bash
set -eu
set -o pipefail
set -o errtrace

DOCKER_VERSION_FALLBACK=5:29.8.2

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

function get_full_version() {
    local version="${1}"
    local full_version

    full_version="$(apt-cache madison docker-ce |
        grep "${version}" |
        head -n1 |
        awk '{print $3}' || true)"

    if [[ -z "${full_version}" ]]; then
        echo "ERROR: docker-ce version ${version} not found in the docker apt repository" >&2
        echo "Available versions:" >&2
        apt-cache madison docker-ce >&2 || true
        return 1
    fi

    echo "${full_version}"
}

function install_docker() {
    local full_version
    local version="${1}"

    maybe_install_apt_pkg "lsb-release" "*"
    maybe_install_apt_pkg "curl" "*"
    maybe_install_apt_pkg "gpg" "*"

    # Add the docker apt repo FIRST, then refresh indexes, and only then
    # resolve the requested version — madison can only see the repo's
    # packages after this
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    echo "deb [arch=$(dpkg --print-architecture) \
        signed-by=/etc/apt/keyrings/docker.asc] \
        https://download.docker.com/linux/ubuntu \
        $(. /etc/os-release && echo "$VERSION_CODENAME") \
        stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

    sudo apt update -y -qq

    full_version="$(get_full_version "${version}")"

    maybe_install_apt_pkg "containerd.io" "*"
    maybe_install_apt_pkg "docker-ce" "${full_version}"
    apt_hold_pkg "docker-ce"
    maybe_install_apt_pkg "docker-ce-cli" "${full_version}"
    apt_hold_pkg "docker-ce-cli"
    if [[ -n "${USER:-}" ]]; then
        sudo usermod -aG docker "${USER}"
    fi

    docker --version
}

function main() {
    local version="${1:-$DOCKER_VERSION_FALLBACK}"

    install_docker "${version}"
}

if [[ "$0" == "${BASH_SOURCE[0]:-}" ]]; then
    main "${@}"
fi
