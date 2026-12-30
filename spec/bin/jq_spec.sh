# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v jq)" ]]; then
    echo \
        "jq is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_JQ_FALLBACK_VERSION="$(
    grep -m 1 JQ_VERSION_FALLBACK "${PWD}/bin/install/jq.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/jq.sh" 2>/dev/null
    else
        "${PWD}/bin/install/jq.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function jq_version() {
    jq --version | cut -d'-' -f2
}

Describe 'jq installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of jq is present'
		When call jq_version
		The stdout should equal "${EXPECTED_JQ_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End

Describe 'jq installation with specified version'
	BeforeAll "setup_install 1.7.1"

	It 'verified specified version of jq is present'
		When call jq_version
		The stdout should equal "1.7.1"
		The stderr should be blank
		The status should be success
	End
End
