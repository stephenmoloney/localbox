# shellcheck shell=bash disable=SC2148

if pipx list --json 2>/dev/null | grep -q '"jmespath"'; then
    echo \
        "jmespath is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_JMESPATH_FALLBACK_VERSION="$(
    grep -m 1 JMESPATH_VERSION_FALLBACK "${PWD}/bin/install/jmespath.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/jmespath.sh" 2>/dev/null
    else
        "${PWD}/bin/install/jmespath.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function jmespath_version() {
    pipx list --json | jq -r '.venvs.jmespath.metadata.package_version'
}

Describe 'jmespath installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of jmespath is present'
		When call jmespath_version
		The stdout should equal "${EXPECTED_JMESPATH_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
