# Vectolith Labs CI

Self-hosted CI runner management for Vectolith Labs repositories. The service monitors configured GitHub Actions repositories, provisions ephemeral CPU-only runners, and publishes execution results.

## Requirements

- Ubuntu 26.04 on x86_64 or aarch64
- systemd and Docker Engine
- A GitHub token with Actions read/write and self-hosted runner administration permissions
- No GPU or KVM required

## Install

Create `/etc/vectolith-ci.env` with `REPO=ORG/REPOSITORY`, `TOKEN=...`, and `RUNNER_LABEL=gha,ubuntu-26.04`. Protect it with `chmod 600`.

```bash
sudo ./setup.sh
sudo ./start.sh
sudo systemctl status vectolith-ci.service
sudo journalctl -u vectolith-ci.service -f
```

The systemd service is the default and starts at boot. It polls queued jobs and creates one-use JIT runner containers. Set `RUNNER_MODE=container` to use the manager's container path directly instead of the systemd-managed host service.

## Manage

```bash
sudo systemctl start vectolith-ci.service
sudo systemctl stop vectolith-ci.service
sudo systemctl restart vectolith-ci.service
sudo systemctl status vectolith-ci.service
```

Runner jobs use the `self-hosted`, `linux`, architecture, `gha`, and `ubuntu-26.04` labels. The runner image is CPU-only; GPU and KVM are optional and never required.
