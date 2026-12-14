FROM ubuntu:26.04

ARG TARGETARCH
ARG ENABLE_CUDA=0
ENV DEBIAN_FRONTEND=noninteractive
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl jq libicu-dev libcurl4t64 git python3 python3-venv build-essential cmake; \
    rm -rf /var/lib/apt/lists/*

# CUDA is an explicit opt-in, x86_64-only build enhancement. CPU builds never contact NVIDIA repositories.
RUN set -eux; \
    if [ "$ENABLE_CUDA" = "1" ] && [ "${TARGETARCH:-$(dpkg --print-architecture)}" = "amd64" ]; then \
      . /etc/os-release; \
      case "$ID:$VERSION_ID:$(dpkg --print-architecture)" in ubuntu:26.04:amd64) \
        keyring="cuda-keyring_1.1-1_all.deb"; \
        if curl --fail --location --silent --show-error "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu${VERSION_ID//./}/x86_64/$keyring" -o "/tmp/$keyring"; then \
          dpkg -i "/tmp/$keyring"; apt-get update; \
          apt-get install -y --no-install-recommends cuda-nvcc libcublas-dev; \
          rm -f "/tmp/$keyring"; rm -rf /var/lib/apt/lists/*; \
        else echo "NVIDIA CUDA repository unavailable for $ID $VERSION_ID; skipping optional CUDA layer."; fi ;; \
        *) echo "CUDA repository unsupported for $ID $VERSION_ID; skipping optional CUDA layer." ;; \
      esac; \
    else echo "CUDA disabled or non-x86_64 target; building CPU-only runner."; fi

RUN set -eux; \
    case "${TARGETARCH:-$(dpkg --print-architecture)}" in amd64) RUNNER_ARCH=x64 ;; arm64) RUNNER_ARCH=arm64 ;; *) echo "Unsupported runner architecture: ${TARGETARCH:-$(dpkg --print-architecture)}" >&2; exit 1 ;; esac; \
    release_json="$(curl --fail --silent --show-error https://api.github.com/repos/actions/runner/releases/latest)"; \
    version="$(printf '%s' "$release_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].removeprefix("v"))')"; \
    asset="actions-runner-linux-${RUNNER_ARCH}-${version}.tar.gz"; \
    asset_json="$(printf '%s' "$release_json" | ASSET="$asset" python3 -c 'import json,sys,os; a=[x for x in json.load(sys.stdin)["assets"] if x["name"]==os.environ["ASSET"]]; assert len(a)==1, "runner release asset missing or ambiguous"; print(json.dumps(a[0]))')"; \
    url="$(printf '%s' "$asset_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["browser_download_url"])')"; \
    digest="$(printf '%s' "$asset_json" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("digest") or ""; assert d.startswith("sha256:"), "release asset has no SHA-256 digest"; print(d.split(":",1)[1])')"; \
    curl --fail --location --silent --show-error "$url" -o /tmp/runner.tar.gz; \
    echo "$digest  /tmp/runner.tar.gz" | sha256sum --check --strict; \
    useradd --create-home --uid 1000 runner; \
    install -d -o runner -g runner /opt/vectolith-runner; \
    tar -xzf /tmp/runner.tar.gz -C /opt/vectolith-runner; \
    chown -R runner:runner /opt/vectolith-runner; \
    rm -f /tmp/runner.tar.gz

WORKDIR /opt/vectolith-runner
COPY entrypoint.sh /entrypoint.sh
RUN chmod 0755 /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
