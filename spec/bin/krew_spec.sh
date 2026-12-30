# shellcheck shell=bash disable=SC2148

if kubectl krew version &>/dev/null; then
    echo \
        "krew is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_KREW_FALLBACK_VERSION="$(
    grep -m 1 KREW_VERSION_FALLBACK "${PWD}/bin/install/krew.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/krew.sh" 2>/dev/null
    else
        "${PWD}/bin/install/krew.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function krew_version() {
    if [[ -e "${HOME}/.krew/bin" ]] &&
        [[ -z "$(grep "${HOME}/.krew/bin" <<<"${PATH}" 2>/dev/null || true)" ]]; then
        export PATH="${PATH}:${HOME}/.krew/bin"
    fi
    kubectl krew version |
        awk NR==2 |
        awk '{print $2}'
}

Describe 'krew installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of krew is present'
		When call krew_version
		The stdout should equal "${EXPECTED_KREW_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
