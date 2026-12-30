# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v nerdctl)" ]]; then
    echo \
        "nerdctl is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_NERDCTL_FALLBACK_VERSION="$(
    grep -m 1 NERDCTL_VERSION_FALLBACK "${PWD}/bin/install/nerdctl.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/nerdctl.sh" 2>/dev/null
    else
        "${PWD}/bin/install/nerdctl.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function nerdctl_version() {
    nerdctl version --client | cut -d' ' -f3
}

Describe 'nerdctl installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of nerdctl is present'
		When call nerdctl_version
		The stdout should equal "${EXPECTED_NERDCTL_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
