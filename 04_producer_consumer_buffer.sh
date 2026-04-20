#!/usr/bin/env bash

set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

CAPACITY=${CAPACITY:-3}
TOTAL_ITEMS=${TOTAL_ITEMS:-8}
PRODUCER_DELAY=${PRODUCER_DELAY:-0.4}
CONSUMER_DELAY=${CONSUMER_DELAY:-0.8}
PRODUCTS=(packet_A packet_B packet_C packet_D packet_E)

init_demo "producer_consumer"
trap demo_cleanup EXIT

BUFFER_DIR="$WORKDIR/buffer"
LOCKFILE="$WORKDIR/buffer.lock"
mkdir -p "$BUFFER_DIR"
: > "$LOCKFILE"

producer() {
    local produced=0
    while (( produced < TOTAL_ITEMS )); do
        local buffer_fd count item
        open_lock_fd buffer_fd "$LOCKFILE" rw
        flock -x "$buffer_fd"
        count=$(find "$BUFFER_DIR" -maxdepth 1 -type f | wc -l)
        if (( count < CAPACITY )); then
            item="${PRODUCTS[$((produced % ${#PRODUCTS[@]}))]}_$((produced + 1))"
            : > "$BUFFER_DIR/$item"
            produced=$((produced + 1))
            log "Producer: a introdus $item. Buffer: $count/$CAPACITY -> $produced/$TOTAL_ITEMS produse total."
        else
            log "Producer: buffer plin ($count/$CAPACITY). Așteaptă."
        fi
        close_fd "$buffer_fd"
        sleep "$PRODUCER_DELAY"
    done
    log "Producer: a terminat producția."
}

consumer() {
    local consumed=0
    while (( consumed < TOTAL_ITEMS )); do
        local buffer_fd item count
        open_lock_fd buffer_fd "$LOCKFILE" rw
        flock -x "$buffer_fd"
        count=$(find "$BUFFER_DIR" -maxdepth 1 -type f | wc -l)
        item=$(ls -1A "$BUFFER_DIR" 2>/dev/null | sort | head -n 1 || true)
        if [[ -n "$item" ]]; then
            rm -f "$BUFFER_DIR/$item"
            consumed=$((consumed + 1))
            log "Consumer: a preluat $item. Buffer rămas: $((count - 1))/$CAPACITY."
        else
            log "Consumer: buffer gol. Așteaptă."
        fi
        close_fd "$buffer_fd"
        sleep "$CONSUMER_DELAY"
    done
    log "Consumer: a terminat consumul."
}

hr
log "Demo: Producer–Consumer cu buffer mărginit."
producer &
producer_pid=$!
consumer &
consumer_pid=$!
wait "$producer_pid"
wait "$consumer_pid"
hr
log "Demo terminat. Ideea-cheie: fără sincronizare corectă apar overflow, underflow sau corupție."
