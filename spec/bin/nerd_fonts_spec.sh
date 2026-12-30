# shellcheck shell=bash disable=SC2148

if fc-list : family 2>/dev/null | grep -q "JetBrainsMono Nerd Font"; then
    echo \
        "Nerd fonts are already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_NERDFONTS_FALLBACK_VERSION="$(
    grep -m 1 NERDFONTS_VERSION_FALLBACK "${PWD}/bin/install/nerd_fonts.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/nerd_fonts.sh" 2>/dev/null
    else
        "${PWD}/bin/install/nerd_fonts.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function nerdfonts_installed() {
    for font in UbuntuMono FiraCode JetBrainsMono; do
        if ! fc-list : family 2>/dev/null | grep -q "${font} Nerd Font"; then
            return 1
        fi
    done
}

Describe 'Nerd fonts installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of nerd fonts is present'
		When call fc-list : family
		The stdout should include "FiraCode Nerd Font"
		The stderr should be blank
		The status should be success
	End

	It 'verify all nerd fonts are installed'
		When call nerdfonts_installed
		The stderr should be blank
		The status should be success
	End
End
