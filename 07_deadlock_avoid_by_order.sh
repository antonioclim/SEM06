#!/usr/bin/env bash

set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

init_demo "deadlock_avoid"
trap demo_cleanup EXIT

: > "$WORKDIR/R1.lock"
: > "$WORKDIR/R2.lock"

worker() {
    local name=$1
    local fd1 fd2
    open_lock_fd fd1 "$WORKDIR/R1.lock" rw
    open_lock_fd fd2 "$WORKDIR/R2.lock" rw

    log "$name cere R1, apoi R2 (ordine unică pentru toată lumea)."
    flock "$fd1"
    log "$name a luat R1."
    sleep 0.5
    flock "$fd2"
    log "$name a luat și R2. Lucrează în secțiunea critică."
    sleep 1
    close_fd "$fd2"
    close_fd "$fd1"
    log "$name a terminat fără deadlock."
}

hr
log "Demo: prevenire prin ordonare globală a resurselor."
worker P1 &
p1=$!
worker P2 &
p2=$!
wait "$p1"
wait "$p2"
hr
log "Am eliminat circular wait. Poate exista așteptare, dar nu blocaj circular."
