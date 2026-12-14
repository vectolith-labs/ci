#!/usr/bin/env bash
set -Eeuo pipefail
if [[ ! -d /run/systemd/system ]]; then
  echo "systemd is not running" >&2
  exit 1
fi
sudo systemctl disable --now vectolith-ci.service
