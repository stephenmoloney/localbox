# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v cosign)" ]]; then
    echo \
        "Cosign is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_COSIGN_FALLBACK_VERSION="$(
    grep -m 1 COSIGN_VERSION_FALLBACK "${PWD}/bin/install/cosign.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/cosign.sh" 2>/dev/null
    else
        "${PWD}/bin/install/cosign.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function cosign_version() {
    cosign version | grep GitVersion | cut -d'v' -f2
}

Describe 'Cosign installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of cosign is present'
		When call cosign_version
		The stdout should equal "${EXPECTED_COSIGN_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
