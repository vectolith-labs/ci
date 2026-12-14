#!/usr/bin/env bash
set -Eeuo pipefail
sd="$(cd "$(dirname "$0")" && pwd)"
: "${REPO:?Set REPO=ORG/REPOSITORY in /etc/vectolith-ci.env}"
: "${TOKEN:?Set TOKEN in /etc/vectolith-ci.env}"
: "${RUNNER_LABEL:=gha,ubuntu-26.04}"
: "${RUNNER_WORK_VOLUME:=/var/lib/vectolith-runners/work}"
mkdir -p "$RUNNER_WORK_VOLUME"
docker build --pull -t vectolith-runner "$sd/images/github-runner"
docker build --pull -t vectolith-runner-manager "$sd/images/github-runners-manager"
exec docker run --rm --init --name vectolith-runner-manager \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$RUNNER_WORK_VOLUME:/var/lib/vectolith-runners/work" \
  -e REPO -e TOKEN -e RUNNER_LABEL -e RUNNER_GROUP_ID -e RUNNER_WORK_VOLUME \
  vectolith-runner-manager
