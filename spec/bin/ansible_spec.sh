# shellcheck shell=bash disable=SC2148

if [[ -n "$(command -v ansible)" ]]; then
    echo \
        "Ansible is already installed, these tests should run on a clean image" \
        2>/dev/stderr
    exit 1
fi

EXPECTED_ANSIBLE_FALLBACK_VERSION="$(
    grep -m 1 ANSIBLE_CORE_VERSION_FALLBACK "${PWD}/bin/install/ansible.sh" |
       cut -d'=' -f2
)"

function setup_install() {
    local version="${1:-}"
    if [[ -z "${version}" ]]; then
        "${PWD}/bin/install/ansible.sh" 2>/dev/null
    else
        "${PWD}/bin/install/ansible.sh" "${version}" 2>/dev/null
    fi
    echo "${FUNCNAME[0]} complete"
}

function setup_uninstall() {
    "${PWD}/bin/install/ansible.sh" 2>/dev/null
    "${PWD}/bin/uninstall/ansible.sh" 2>/dev/null
    echo "${FUNCNAME[0]} complete"
}

function ansible_version() {
    ansible --version | cut -d' ' -f2
}

Describe 'Ansible installation with fallback version'
	BeforeAll "setup_install"

	It 'verify fallback version of ansible is present'
		When call ansible_version
		The stdout should equal "${EXPECTED_ANSIBLE_FALLBACK_VERSION}"
		The stderr should be blank
		The status should be success
	End
End

Describe 'Ansible installation with specified version'
	BeforeAll "setup_install 2.18.1"

	It 'verified specified version of ansible is present'
		When call ansible_version
		The stdout should equal "2.18.1"
		The stderr should be blank
		The status should be success
	End
End

Describe 'Ansible uninstallation removes ansible'
    BeforeAll "setup_uninstall"

    It 'verify ansible is uninstalled'
		When call ansible_version
        The stderr should include "No such file or directory"
        The status should be failure
    End
End
