# GitHub Runner

CPU-only, multi-architecture GitHub Actions runner image based on Ubuntu 26.04. The build resolves the latest `actions/runner` release from the GitHub Releases API and verifies the asset SHA-256 digest before extraction.

```bash
./build.sh
```

No GPU or KVM is required. `nvidia-smi` is informational only.
