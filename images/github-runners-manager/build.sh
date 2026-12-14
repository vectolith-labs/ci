#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
docker build --pull --tag vectolith-runner-manager .
