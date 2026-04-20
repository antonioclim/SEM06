#!/usr/bin/env bash

set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

CHAIRS=${CHAIRS:-3}
CUSTOMERS=${CUSTOMERS:-8}
CUT_TIME=${CUT_TIME:-1.2}
ARRIVAL_DELAYS=(0 0.2 0.3 0.4 1.4 1.6 1.8 2.0)

init_demo "barber"
trap demo_cleanup EXIT

LOCKFILE="$WORKDIR/barber.lock"
QUEUEFILE="$WORKDIR/queue.txt"
DONEFILE="$WORKDIR/arrivals_done.flag"
: > "$LOCKFILE"
: > "$QUEUEFILE"

barber() {
    local served=0
    while true; do
        local lock_fd customer=""
        open_lock_fd lock_fd "$LOCKFILE" rw
        flock -x "$lock_fd"
        if [[ -s "$QUEUEFILE" ]]; then
            customer=$(head -n 1 "$QUEUEFILE")
            tail -n +2 "$QUEUEFILE" > "$QUEUEFILE.tmp" || true
            mv "$QUEUEFILE.tmp" "$QUEUEFILE"
            log "Bărbierul cheamă clientul $customer din coadă."
        elif [[ -f "$DONEFILE" ]]; then
            close_fd "$lock_fd"
            break
        fi
        close_fd "$lock_fd"

        if [[ -n "$customer" ]]; then
            log "Bărbierul tunde clientul $customer."
            sleep "$CUT_TIME"
            ((served+=1))
            log "Bărbierul a terminat clientul $customer. Total serviți: $served."
        else
            log "Bărbierul doarme: nu există clienți în așteptare."
            sleep 0.4
        fi
    done
    log "Bărbierul închide prăvălia."
}

customer() {
    local id=$1
    local delay=$2
    sleep "$delay"

    local lock_fd waiting
    open_lock_fd lock_fd "$LOCKFILE" rw
    flock -x "$lock_fd"
    waiting=$(grep -cve '^$' "$QUEUEFILE" 2>/dev/null || true)
    if (( waiting < CHAIRS )); then
        printf '%s\n' "$id" >> "$QUEUEFILE"
        waiting=$((waiting + 1))
        log "Clientul $id intră și se așază. Locuri ocupate în sala de așteptare: $waiting/$CHAIRS."
    else
        log "Clientul $id pleacă: nu mai sunt locuri libere."
    fi
    close_fd "$lock_fd"
}

hr
log "Demo: Sleeping Barber cu $CHAIRS scaune de așteptare și $CUSTOMERS clienți."
barber &
barber_pid=$!

customer_pids=()
for id in $(seq 1 "$CUSTOMERS"); do
    idx=$((id - 1))
    delay=${ARRIVAL_DELAYS[$idx]:-2.0}
    customer "$id" "$delay" &
    customer_pids+=("$!")
done

for pid in "${customer_pids[@]}"; do
    wait "$pid"
done

touch "$DONEFILE"
wait "$barber_pid"
hr
log "Demo terminat. Situația ilustrată: resursă unică + coadă finită + pierdere de cereri."
