# shellcheck shell=bash disable=SC2148

if [[ -d "${HOME}/.tmux/plugins/tpm" ]]; then
    echo \
        "tmux plugin manager is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_TPM_FALLBACK_VERSION="$(
    grep -m 1 TMUX_PLUGIN_MANAGER_VERSION_FALLBACK "${PWD}/bin/install/tmux_plugin_manager.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/tmux_plugin_manager.sh" 2>/dev/null
    else
        "${PWD}/bin/install/tmux_plugin_manager.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function tpm_git_tag() {
    git -C "${HOME}/.tmux/plugins/tpm" tag --points-at HEAD | head -n 1
}

Describe 'tmux plugin manager installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of tpm is checked out'
		When call tpm_git_tag
		The stdout should equal "${EXPECTED_TPM_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End
