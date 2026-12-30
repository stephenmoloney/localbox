# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v az)" ]]; then
    echo \
        "Azure CLI is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_AZURE_CLI_FALLBACK_VERSION="$(
    grep -m 1 AZURE_CLI_VERSION_FALLBACK "${PWD}/bin/install/azure_cli.sh" |
       cut -d'=' -f2 |
       tr -d '"'
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/azure_cli.sh" 2>/dev/null
    else
        "${PWD}/bin/install/azure_cli.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function az_version() {
    az version --output tsv --query azure-cli
}

Describe 'Azure CLI installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of az is present'
		When call az_version
		The stdout should equal "${EXPECTED_AZURE_CLI_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
