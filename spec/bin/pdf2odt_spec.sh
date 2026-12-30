# shellcheck shell=bash disable=SC2148

if pipx list --json 2>/dev/null | grep -q '"pdf2odt"'; then
    echo \
        "pdf2odt is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_PDF2ODT_FALLBACK_VERSION="$(
    grep -m 1 PDF2ODT_VERSION_FALLBACK "${PWD}/bin/install/pdf2odt.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/pdf2odt.sh" 2>/dev/null
    else
        "${PWD}/bin/install/pdf2odt.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function pdf2odt_version() {
    pipx list --json | jq -r '.venvs.pdf2odt.metadata.package_version'
}

Describe 'pdf2odt installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of pdf2odt is present'
		When call pdf2odt_version
		The stdout should equal "${EXPECTED_PDF2ODT_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
