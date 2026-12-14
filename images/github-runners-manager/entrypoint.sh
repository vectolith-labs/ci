#!/usr/bin/env bash
set -Eeuo pipefail
: "${REPO:?REPO must be ORG/REPOSITORY}"
: "${TOKEN:?TOKEN must be supplied through environment or secret}"
: "${RUNNER_LABEL:=gha,ubuntu-26.04}"
args=(--repo "$REPO" --token "$TOKEN")
IFS=',' read -r -a labels <<< "$RUNNER_LABEL"
for label in "${labels[@]}"; do args+=(--runner-label "$label"); done
exec /opt/venv/bin/python /opt/vectolith-runner-manager/manager.py "${args[@]}"
