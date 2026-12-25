# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v asdf)" ]]; then
   echo \
        "asdf is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_ASDF_FALLBACK_VERSION="$(
    grep -m 1 ASDF_VERSION_FALLBACK "${PWD}/bin/install/asdf.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/asdf.sh" 2>/dev/null
    else
        "${PWD}/bin/install/asdf.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function setup_uninstall() {
    "${PWD}/bin/install/asdf.sh" 2>/dev/null
    "${PWD}/bin/uninstall/asdf.sh" 2>/dev/null
    echo "${FUNCNAME[0]} complete"
}

function asdf_version() {
    # extract the x.y.z version regardless of the surrounding output format
    # (handles both "v0.19.0" and "asdf version v0.20.2 (revision abc123)");
    # propagate asdf's own failure (e.g. command not found) instead of
    # letting the pipeline's last command (head) mask it
    local out
    out="$(asdf --version)" || return 1
    grep -oE '[0-9]+\.[0-9]+\.[0-9]+' <<<"${out}" | head -1
}

Describe 'asdf installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of asdf is present'
		When call asdf_version
		The stdout should equal "${EXPECTED_ASDF_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End

Describe 'asdf installation with specified version'
	BeforeAll "setup_install 0.19.0"

	It 'verified specified version of asdf is present'
		When call asdf_version
		The stdout should equal "0.19.0"
		The stderr should be blank
		The status should be success
	End
End

Describe 'asdf uninstallation removes asdf'
    BeforeAll "setup_uninstall"

    It 'verify asdf is uninstalled'
		When call asdf_version
        The stderr should not be blank
        The status should be failure
    End
End
