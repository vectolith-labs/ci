#!/usr/bin/env bash
set -Eeuo pipefail
sd="$(cd "$(dirname "$0")" && pwd)"
if [[ "$(id -u)" -ne 0 ]]; then exec sudo "$0" "$@"; fi
. /etc/os-release
[[ "${ID:-}" == ubuntu && "${VERSION_ID:-}" == 26.04 ]] || { echo "Ubuntu 26.04 required: ${PRETTY_NAME:-unknown}" >&2; exit 1; }
case "$(uname -m)" in x86_64|aarch64) ;; *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;; esac
apt-get update
apt-get install -y ca-certificates curl git docker.io python3 python3-venv
systemctl enable --now docker
install -d -m 0755 /opt/vectolith-ci /var/lib/vectolith-runners/work
chown -R 1000:1000 /var/lib/vectolith-runners/work
if [[ "$sd" != /opt/vectolith-ci ]]; then cp -a "$sd/." /opt/vectolith-ci/; fi
chmod 0755 /opt/vectolith-ci/*.sh /opt/vectolith-ci/images/github-runner/*.sh /opt/vectolith-ci/images/github-runners-manager/*.sh
if [[ ! -f /etc/vectolith-ci.env ]]; then
  install -m 0600 /dev/null /etc/vectolith-ci.env
  cat >&2 <<'EOF'
Configure /etc/vectolith-ci.env:
REPO=ORG/REPOSITORY
TOKEN=GitHub token with Actions and runner administration permissions
RUNNER_LABEL=gha,ubuntu-26.04
Then run: systemctl enable --now vectolith-ci.service
EOF
fi
install -m 0644 /opt/vectolith-ci/vectolith-ci.service /etc/systemd/system/vectolith-ci.service
systemctl daemon-reload
