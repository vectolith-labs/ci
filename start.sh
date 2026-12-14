#!/usr/bin/env bash
set -Eeuo pipefail
sd="$(cd "$(dirname "$0")" && pwd)"
unit="vectolith-ci.service"
if [[ "${RUNNER_MODE:-systemd}" == "container" ]]; then
  exec "$sd/start-github-runner-manager.sh"
fi
if [[ ! -d /run/systemd/system ]]; then
  echo "systemd is not running; use RUNNER_MODE=container for the existing Docker manager path" >&2
  exit 1
fi
sudo install -m 0644 "$sd/vectolith-ci.service" "/etc/systemd/system/$unit"
sudo systemctl daemon-reload
sudo systemctl enable --now "$unit"
sudo systemctl --no-pager --full status "$unit"
