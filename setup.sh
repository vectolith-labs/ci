#!/usr/bin/env bash
set -Eeuo pipefail
sd="$(cd "$(dirname "$0")" && pwd)"
if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo "$0" "$@"
fi
. /etc/os-release
if [[ "${ID:-}" != ubuntu || "${VERSION_ID:-}" != 26.04 ]]; then
  echo "Supported host is Ubuntu 26.04; found ${PRETTY_NAME:-unknown}" >&2
  exit 1
fi
case "$(uname -m)" in x86_64|aarch64) ;; *) echo "Unsupported host architecture: $(uname -m)" >&2; exit 1 ;; esac
apt-get update
apt-get install -y ca-certificates curl git docker.io python3 python3-venv
systemctl enable --now docker
install -d -m 0755 /etc/vectolith-ci
if [[ ! -f /etc/vectolith-ci.env ]]; then
  install -m 0600 /dev/null /etc/vectolith-ci.env
  cat >&2 <<'EOF'
Created /etc/vectolith-ci.env. Set REPO=ORG/REPOSITORY and TOKEN=your GitHub token,
then run ./start.sh. Add RUNNER_LABEL=gha,ubuntu-26.04 if desired.
EOF
fi
install -d -m 0755 /var/lib/vectolith-runners/work
install -m 0644 "$sd/vectolith-ci.service" /etc/systemd/system/vectolith-ci.service
systemctl daemon-reload
