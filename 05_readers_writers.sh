#!/usr/bin/env bash

set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

READ_DELAY=${READ_DELAY:-1.5}
WRITE_DELAY=${WRITE_DELAY:-1.5}

init_demo "readers_writers"
trap demo_cleanup EXIT

LOCKFILE="$WORKDIR/db.lock"
DBFILE="$WORKDIR/database.txt"
: > "$LOCKFILE"
cat > "$DBFILE" <<DB
100, Ana, București
101, Matei, Iași
102, Ioana, Cluj
DB

reader() {
    local id=$1
    local read_fd lines
    open_lock_fd read_fd "$LOCKFILE" rw
    log "Reader $id cere lock shared."
    flock -s "$read_fd"
    lines=$(wc -l < "$DBFILE")
    log "Reader $id citește. Înregistrări vizibile: $lines."
    sleep "$READ_DELAY"
    log "Reader $id termină lectura."
    close_fd "$read_fd"
}

writer() {
    local write_fd
    open_lock_fd write_fd "$LOCKFILE" rw
    log "Writer cere lock exclusiv. Dacă există cititori activi, va aștepta."
    flock -x "$write_fd"
    log "Writer a obținut lock exclusiv și scrie în baza de date."
    printf '%s\n' "103, Maria, Timișoara" >> "$DBFILE"
    sleep "$WRITE_DELAY"
    log "Writer termină scrierea și eliberează baza de date."
    close_fd "$write_fd"
}

hr
log "Demo: Readers–Writers. Mai mulți cititori pot coexista; un scriitor cere exclusivitate."
reader 1 &
r1=$!
reader 2 &
r2=$!
sleep 0.2
writer &
w=$!
sleep 0.2
reader 3 &
r3=$!

wait "$r1"
wait "$r2"
wait "$w"
wait "$r3"
hr
log "Demo terminat. Observație: lock-ul shared permite citiri concurente, dar blochează scrierea exclusivă."
