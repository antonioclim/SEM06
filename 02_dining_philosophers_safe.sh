#!/usr/bin/env bash

set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

PHILOSOPHERS=${PHILOSOPHERS:-5}
THINK_TIME=${THINK_TIME:-1}
EAT_TIME=${EAT_TIME:-1}

init_demo "dining"
trap demo_cleanup EXIT

for fork_id in $(seq 1 "$PHILOSOPHERS"); do
    : > "$WORKDIR/fork_${fork_id}.lock"
done

philosopher() {
    local id=$1
    local left=$id
    local right=$(( id == PHILOSOPHERS ? 1 : id + 1 ))
    local first=$left
    local second=$right
    local fd_first fd_second

    if (( right < left )); then
        first=$right
        second=$left
    fi

    log "Filozoful $id gândește. Are nevoie de furculițele $left și $right."
    sleep "$THINK_TIME"

    open_lock_fd fd_first "$WORKDIR/fork_${first}.lock" rw
    open_lock_fd fd_second "$WORKDIR/fork_${second}.lock" rw

    log "Filozoful $id cere mai întâi furculița $first (ordine globală)."
    flock "$fd_first"
    log "Filozoful $id a luat furculița $first."
    sleep 0.2

    log "Filozoful $id cere apoi furculița $second."
    flock "$fd_second"
    log "Filozoful $id a luat furculița $second și începe să mănânce."
    sleep "$EAT_TIME"

    log "Filozoful $id termină și eliberează ambele resurse."
    close_fd "$fd_second"
    close_fd "$fd_first"
}

hr
log "Demo: Dining Philosophers sigur prin ordonarea resurselor."
for id in $(seq 1 "$PHILOSOPHERS"); do
    philosopher "$id" &
done
wait
hr
log "Toți filozofii au terminat. Nu a apărut circular wait."
