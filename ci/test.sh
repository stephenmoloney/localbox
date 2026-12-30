#!/usr/bin/env bash
# shellcheck disable=SC2128
# set -euo pipefail

export RUN_TESTS="${1:-serial}"

function build_docker_image() {
    docker build \
        --tag local/shellspec-ubuntu:latest \
        -f shellspec.Dockerfile ./
}

function run_job() {
    local spec_path="${1}"
    local exit_code

    echo "Executing spec ${spec_path}"
    docker run \
        --rm \
        -i \
        --cpus=4 \
        -v "${PWD}":/localbox \
        --user ubuntu \
        local/shellspec-ubuntu:latest \
        shellspec \
        --shell bash \
        --log-file "/localbox/${spec_path}.log" \
        "${spec_path}" </dev/null
    exit_code=$?

    echo "Finished executing spec ${spec_path}"
    return "${exit_code}"
}
export -f run_job

function serial_execution() {
    local spec
    local exit_code
    local -a spec_list
    local -a failed_specs=()

    shopt -s nullglob
    spec_list=(./spec/bin/*_spec.sh)
    shopt -u nullglob

    if [[ "${#spec_list[@]}" -eq 0 ]]; then
        echo "No spec files found in ./spec/bin" >/dev/stderr
        return 1
    fi

    for spec in "${spec_list[@]}"; do
        echo "Executing test ${spec}"
        if run_job "${spec}"; then
            exit_code=0
        else
            exit_code=$?
            failed_specs+=("${spec}")
        fi
        echo "Finished executing test ${spec}"
        echo "Exit code: ${exit_code}"
    done

    if [[ "${#failed_specs[@]}" -gt 0 ]]; then
        echo "FAILED specs:" >/dev/stderr
        for spec in "${failed_specs[@]}"; do
            echo "  ${spec}" >/dev/stderr
        done
        return 1
    fi
}

function execute_tests() {
    build_docker_image
    serial_execution
}

function execute_test() {
    local spec_file="${1:-}"
    local use_docker="${2:-}"

    if [[ -z "${spec_file}" ]]; then
        echo "spec_file is required" >/dev/stderr
        return 1
    fi

    if [[ "${use_docker}" == "true" ]]; then
        build_docker_image
        run_job "${spec_file}"
    else
        shellspec \
            --shell bash \
            --log-file "${spec_file}.log" \
            "${spec_file}"
    fi
}
