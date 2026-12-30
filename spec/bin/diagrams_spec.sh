# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v diagrams)" ]]; then
    echo \
        "Diagrams is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_DIAGRAMS_FALLBACK_VERSION="$(
    grep -m 1 DIAGRAMS_VERSION_FALLBACK "${PWD}/bin/install/diagrams.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/diagrams.sh" 2>/dev/null
    else
        "${PWD}/bin/install/diagrams.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function diagrams_version() {
    pipx list --json | jq -r '.venvs.diagrams.metadata.package_version'
}

Describe 'Diagrams installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of diagrams is present'
		When call diagrams_version
		The stdout should equal "${EXPECTED_DIAGRAMS_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
