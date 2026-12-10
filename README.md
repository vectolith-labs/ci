# Vectolith Labs CI

Private CI runner management for Vectolith Labs repositories. The service monitors configured branches, runs each repository's local test entrypoint, and publishes logs and result summaries to the Vectolith Labs CI results branch.

## How it works

- Monitor Vectolith Labs repositories for new commits.
- Check out the requested commit on a self-hosted runner.
- Run the target repository's local CI script and collect logs.
- Publish result summaries and statuses through the GitHub API.

## Add a CI node

Run only inside a fresh VM. Do not run this setup on a personal workstation.

```bash
git clone https://github.com/vectolith-labs/ci
./ci/setup.sh
./ci/start.sh id-node
```
