#!/usr/bin/env bash
set -Eeuo pipefail
sd="$(cd "$(dirname "$0")" && pwd)"
cd "$sd"
exec bash ./run.sh "${1:?usage: service.sh NODE}"
