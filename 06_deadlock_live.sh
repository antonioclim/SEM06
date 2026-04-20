#!/usr/bin/env bash

set -uo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

init_demo "deadlock_live"
trap demo_cleanup EXIT

R1="$WORKDIR/R1.lock"
R2="$WORKDIR/R2.lock"
: > "$R1"
: > "$R2"

worker() {
    local name=$1
    local first=$2
    local second=$3
    local fd_first fd_second

    open_lock_fd fd_first "$WORKDIR/${first}.lock" rw
    open_lock_fd fd_second "$WORKDIR/${second}.lock" rw

    log "$name ia resursa $first."
    flock "$fd_first"
    log "$name deține $first și cere $second."
    sleep 1
    flock "$fd_second"
    log "$name a obținut și $second. Această linie nu ar trebui să apară în demo-ul de deadlock."
    close_fd "$fd_second"
    close_fd "$fd_first"
}

hr
log "Demo: apariție controlată a unui deadlock."
worker P1 R1 R2 &
p1=$!
worker P2 R2 R1 &
p2=$!

sleep 4
if kill -0 "$p1" 2>/dev/null && kill -0 "$p2" 2>/dev/null; then
    log "După 4 secunde, ambele procese sunt încă active: fiecare ține o resursă și o așteaptă pe cealaltă."
    ps -o pid=,stat=,etime=,cmd= -p "$p1","$p2"
    log "Interpretare: mutual exclusion + hold and wait + no preemption + circular wait."
else
    log "Demo-ul nu a produs deadlock-ul așteptat. Repornește scriptul."
fi

kill "$p1" "$p2" >/dev/null 2>&1 || true
wait "$p1" >/dev/null 2>&1 || true
wait "$p2" >/dev/null 2>&1 || true
hr
log "Deadlock-ul demonstrativ a fost întrerupt controlat."
