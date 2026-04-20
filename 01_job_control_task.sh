#!/usr/bin/env bash

set -euo pipefail

steps=${1:-15}
delay=${2:-1}
label=${3:-job-demo}

printf 'Pornesc %s | PID=%s | pași=%s | delay=%s sec\n' "$label" "$$" "$steps" "$delay"
for i in $(seq 1 "$steps"); do
    printf '%s | PID=%s | pas %02d/%02d\n' "$label" "$$" "$i" "$steps"
    sleep "$delay"
done
printf '%s | PID=%s | terminat normal\n' "$label" "$$"
