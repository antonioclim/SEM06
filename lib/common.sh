#!/usr/bin/env bash

set -uo pipefail

log() {
    printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"
}

hr() {
    printf '%*s\n' 72 '' | tr ' ' '-'
}

require_cmd() {
    local cmd=$1
    if ! command -v "$cmd" >/dev/null 2>&1; then
        printf 'Eroare: comanda necesară "%s" nu există în PATH.\n' "$cmd" >&2
        exit 1
    fi
}

init_demo() {
    local name=${1:-demo}
    require_cmd flock
    local base="${TMPDIR:-/tmp}"
    local stamp
    stamp="$(date +%Y%m%d_%H%M%S)_$$"
    if [[ -n "${OS6_BASE:-}" ]]; then
        mkdir -p "$OS6_BASE"
        WORKDIR="$OS6_BASE/${name}_${stamp}"
        mkdir -p "$WORKDIR"
    else
        WORKDIR="$(mktemp -d "$base/${name}_${stamp}_XXXX")"
    fi
    export WORKDIR
    log "Directorul de lucru: $WORKDIR"
    if [[ "${KEEP_DEMO_FILES:-0}" == "1" ]]; then
        log "Fișierele demonstrative vor fi păstrate după terminare."
    fi
}

demo_cleanup() {
    local code=$?
    if [[ "${KEEP_DEMO_FILES:-0}" != "1" && -n "${WORKDIR:-}" && -d "${WORKDIR:-}" ]]; then
        rm -rf "$WORKDIR"
    elif [[ -n "${WORKDIR:-}" && -d "${WORKDIR:-}" ]]; then
        log "Fișiere păstrate în: $WORKDIR"
    fi
    return $code
}

open_lock_fd() {
    local __var_name=$1
    local file=$2
    local mode=${3:-rw}
    local __fd_value
    local -n __out_ref="$__var_name"
    case "$mode" in
        read)
            exec {__fd_value}<"$file"
            ;;
        write)
            exec {__fd_value}>"$file"
            ;;
        rw|*)
            exec {__fd_value}<>"$file"
            ;;
    esac
    __out_ref=$__fd_value
}

close_fd() {
    local fd=$1
    flock -u "$fd" 2>/dev/null || true
    eval "exec ${fd}>&-" 2>/dev/null || true
    eval "exec ${fd}<&-" 2>/dev/null || true
}
