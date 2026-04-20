#!/usr/bin/env bash

set -euo pipefail

DURATION=${1:-8}
LABEL=${2:-cpu-hog}
NICE_VALUE=$(ps -o ni= -p $$ | tr -d ' ')

printf '%s | PID=%s | nice=%s | rulez %s secunde\n' "$LABEL" "$$" "$NICE_VALUE" "$DURATION"
end=$((SECONDS + DURATION))
count=0
while (( SECONDS < end )); do
    count=$((count + 1))
done
printf '%s | PID=%s | terminat | iterații=%s\n' "$LABEL" "$$" "$count"
