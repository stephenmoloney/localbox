# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v black)" ]]; then
    echo \
        "Black is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_BLACK_FALLBACK_VERSION="$(
    grep -m 1 BLACK_VERSION_FALLBACK "${PWD}/bin/install/black.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/black.sh" 2>/dev/null
    else
        "${PWD}/bin/install/black.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function black_version() {
    black --version | cut -d' ' -f2
}

Describe 'Black installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of black is present'
		When call black_version
		The stdout should equal "${EXPECTED_BLACK_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
