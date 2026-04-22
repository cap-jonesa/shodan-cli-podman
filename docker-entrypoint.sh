#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${HOME}" /workspace

if [ "$#" -eq 0 ]; then
  set -- shodan
fi

if [ "${1}" = "shodan" ]; then
  exec "$@"
fi

exec shodan "$@"
