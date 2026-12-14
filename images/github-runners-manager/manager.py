import argparse
import os
import platform
import sys
import time
import traceback

import docker
import requests
from github import Auth, Github


def start_mainloop(args):
    client = docker.from_env()
    repository = Github(auth=Auth.Token(args.token)).get_repo(args.repo)
    arch = "ARM64" if platform.machine().lower() in ("aarch64", "arm64") else "X64"
    runner_labels = ["self-hosted", "linux", arch, *args.runner_label]
    while True:
        try:
            for workflow in repository.get_workflows():
                for run in workflow.get_runs(status="queued"):
                    for job in run.jobs():
                        if job.status != "queued" or not set(args.runner_label).issubset(set(job.raw_data.get("labels", []))):
                            continue
                        runner_name = f"vectolith-{job.id}-{int(time.time())}"
                        response = requests.post(
                            f"https://api.github.com/repos/{args.repo}/actions/runners/generate-jitconfig",
                            headers={"Authorization": f"Bearer {args.token}", "Accept": "application/vnd.github+json",
                                     "X-GitHub-Api-Version": "2022-11-28"},
                            json={"name": runner_name, "runner_group_id": args.runner_group_id,
                                  "labels": runner_labels, "work_folder": "/work"}, timeout=30)
                        response.raise_for_status()
                        jit = response.json()["encoded_jit_config"]
                        print(f"Launching {runner_name} on {arch} CPU runner", flush=True)
                        try:
                            client.containers.run("vectolith-runner", jit, entrypoint="/entrypoint.sh",
                                name=runner_name, detach=False, auto_remove=True, user="1000:1000",
                                security_opt=["no-new-privileges:true"],
                                volumes={args.work_volume: {"bind": "/work", "mode": "rw"}})
                        except Exception:
                            traceback.print_exc(file=sys.stdout)
        except Exception:
            traceback.print_exc(file=sys.stdout)
        time.sleep(args.poll_seconds)


def main():
    parser = argparse.ArgumentParser(description="Provision ephemeral CPU-only GitHub Actions runners")
    parser.add_argument("--repo", required=True)
    parser.add_argument("--token", default=os.environ.get("TOKEN"))
    parser.add_argument("--runner-label", action="append", required=True)
    parser.add_argument("--runner-group-id", type=int, default=int(os.environ.get("RUNNER_GROUP_ID", "1")))
    parser.add_argument("--work-volume", default=os.environ.get("RUNNER_WORK_VOLUME", "/var/lib/vectolith-runners/work"))
    parser.add_argument("--poll-seconds", type=int, default=10)
    args = parser.parse_args()
    if not args.token:
        parser.error("TOKEN environment variable is required")
    os.makedirs(args.work_volume, exist_ok=True)
    start_mainloop(args)


if __name__ == "__main__":
    main()
