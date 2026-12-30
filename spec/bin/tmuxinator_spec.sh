# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v tmuxinator)" ]]; then
    echo \
        "tmuxinator is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_TMUXINATOR_FALLBACK_VERSION="$(
    grep -m 1 TMUXINATOR_VERSION_FALLBACK "${PWD}/bin/install/tmuxinator.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/tmuxinator.sh" 2>/dev/null
    else
        "${PWD}/bin/install/tmuxinator.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function tmuxinator_version() {
    tmuxinator version | cut -d' ' -f2
}

Describe 'tmuxinator installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of tmuxinator is present'
		When call tmuxinator_version
		The stdout should equal "${EXPECTED_TMUXINATOR_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
