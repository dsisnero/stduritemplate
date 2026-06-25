#! /bin/bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

crystal run "${SCRIPT_DIR}/test_runner.cr" -- "$@"
