#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -lt 1 || -z "$1" ]]; then
  echo "usage: $0 ENCODED_JIT_CONFIG" >&2
  exit 2
fi

printf 'RUNNER user: '; id
printf 'RUNNER version: '
/opt/vectolith-runner/config.sh --version
printf 'RUNNER workdir: %s\n' "$PWD"
if command -v nvidia-smi >/dev/null 2>&1; then
  echo "RUNNER GPU:"
  nvidia-smi --query-gpu=timestamp,name,driver_version,memory.total,memory.free --format=csv || echo "GPU probe failed; continuing CPU-only"
else
  echo "GPU: none"
fi
exec /opt/vectolith-runner/run.sh --jitconfig "$1"
