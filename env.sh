#!/usr/bin/env bash
set -Eeuo pipefail

vectolith_wget() {
    local out="$1" url="$2"
    mkdir -p "$out"
    (cd "$out" && wget --timestamping "$url")
}

vectolith_export() {
    export "$1=$2"
}

vectolith_printf() {
    local file="$1"
    shift
    printf -- "$@" >> "$file"
}

vectolith_split_hash() {
    local hash="$1"
    printf '%s/%s\n' "${hash:0:2}" "${hash:2}"
}

vectolith_out_for_commit() {
    local repo="$1" commit="$2"
    printf '%s/%s/%s/%s\n' "$VECTOLITH_RESULTS_PATH" "$repo" "$(vectolith_split_hash "$commit")" "$VECTOLITH_NODE"
}

vectolith_set_commit_status() {
    local owner="$1" repo="$2" commit="$3" state="$4" description="$5"
    local path
    path="$(vectolith_split_hash "$commit")"
    curl --fail --silent --show-error --location -X POST \
        -H 'Accept: application/vnd.github+json' \
        -H "Authorization: Bearer ${VECTOLITH_GITHUB_TOKEN:?VECTOLITH_GITHUB_TOKEN is required}" \
        -H 'X-GitHub-Api-Version: 2022-11-28' \
        "https://api.github.com/repos/${owner}/${repo}/statuses/${commit}" \
        -d "{\"state\":\"$state\",\"target_url\":\"$VECTOLITH_RESULTS_REPO/tree/$VECTOLITH_RESULTS_BRANCH/$repo/$path/$VECTOLITH_NODE\",\"description\":\"$description\",\"context\":\"vectolith-ci / $VECTOLITH_NODE\"}"
}

source "${HOME}/.env.sh"

: "${VECTOLITH_RESULTS_MNT:=/mnt}"
: "${VECTOLITH_WORK_PATH:=$(realpath "$HOME")/work}"
: "${VECTOLITH_WORK_BRANCHES:=$VECTOLITH_WORK_PATH/branches}"
: "${VECTOLITH_CI_KEYWORD:=vectolith-ci}"
: "${VECTOLITH_RESULTS_PATH:=$(realpath "$HOME")/results}"
: "${VECTOLITH_RESULTS_REPO:=https://github.com/vectolith-labs/ci}"
: "${VECTOLITH_RESULTS_BRANCH:=results}"
: "${VECTOLITH_RUN_LAST_N:=1}"
: "${VECTOLITH_RUN_SLEEP:=15}"
: "${VECTOLITH_RUN_PUSH_RETRY:=3}"
: "${VECTOLITH_RUN_TIMEOUT:=1800}"
: "${VECTOLITH_RUN_PAUSE:=0}"
export VECTOLITH_RESULTS_MNT VECTOLITH_WORK_PATH VECTOLITH_WORK_BRANCHES VECTOLITH_CI_KEYWORD VECTOLITH_RESULTS_PATH VECTOLITH_RESULTS_REPO VECTOLITH_RESULTS_BRANCH VECTOLITH_RUN_LAST_N VECTOLITH_RUN_SLEEP VECTOLITH_RUN_PUSH_RETRY VECTOLITH_RUN_TIMEOUT VECTOLITH_RUN_PAUSE
