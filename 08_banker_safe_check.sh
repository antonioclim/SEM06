#!/usr/bin/env bash

set -euo pipefail

AVAILABLE_INIT=(3 3 2)
MAX=(
    '7 5 3'
    '3 2 2'
    '9 0 2'
    '2 2 2'
    '4 3 3'
)
ALLOC_INIT=(
    '0 1 0'
    '2 0 0'
    '3 0 2'
    '2 1 1'
    '0 0 2'
)
AVAILABLE=()
ALLOC=()

reset_state() {
    AVAILABLE=("${AVAILABLE_INIT[@]}")
    ALLOC=("${ALLOC_INIT[@]}")
}

vector_from_string() {
    local str=$1
    read -r V1 V2 V3 <<< "$str"
    printf '%s %s %s' "$V1" "$V2" "$V3"
}

need_of() {
    local p=$1
    local m1 m2 m3 a1 a2 a3
    read -r m1 m2 m3 <<< "${MAX[$p]}"
    read -r a1 a2 a3 <<< "${ALLOC[$p]}"
    printf '%s %s %s' "$((m1-a1))" "$((m2-a2))" "$((m3-a3))"
}

vector_le() {
    local x1=$1 x2=$2 x3=$3 y1=$4 y2=$5 y3=$6
    (( x1 <= y1 && x2 <= y2 && x3 <= y3 ))
}

print_state() {
    printf 'Available = [%s %s %s]\n' "${AVAILABLE[0]}" "${AVAILABLE[1]}" "${AVAILABLE[2]}"
    printf '%-4s %-10s %-10s %-10s\n' 'Proc' 'Allocation' 'Max' 'Need'
    local p n1 n2 n3
    for p in 0 1 2 3 4; do
        read -r n1 n2 n3 <<< "$(need_of "$p")"
        printf 'P%-3s %-10s %-10s [%s %s %s]\n' \
            "$p" "[${ALLOC[$p]}]" "[${MAX[$p]}]" "$n1" "$n2" "$n3"
    done
}

safe_sequence() {
    local work=("${AVAILABLE[@]}")
    local finish=(0 0 0 0 0)
    local sequence=()
    local progress p n1 n2 n3 a1 a2 a3 all_done

    while true; do
        progress=0
        for p in 0 1 2 3 4; do
            if (( finish[p] == 0 )); then
                read -r n1 n2 n3 <<< "$(need_of "$p")"
                if vector_le "$n1" "$n2" "$n3" "${work[0]}" "${work[1]}" "${work[2]}"; then
                    read -r a1 a2 a3 <<< "${ALLOC[$p]}"
                    work[0]=$(( work[0] + a1 ))
                    work[1]=$(( work[1] + a2 ))
                    work[2]=$(( work[2] + a3 ))
                    finish[p]=1
                    sequence+=("P$p")
                    progress=1
                fi
            fi
        done
        (( progress == 1 )) || break
    done

    all_done=1
    for p in 0 1 2 3 4; do
        if (( finish[p] == 0 )); then
            all_done=0
            break
        fi
    done

    if (( all_done == 1 )); then
        printf '%s\n' "${sequence[*]}"
        return 0
    fi
    return 1
}

apply_request_and_test() {
    local p=$1 r1=$2 r2=$3 r3=$4
    local a1 a2 a3 n1 n2 n3 seq

    printf '\nCerere analizată: P%s solicită [%s %s %s]\n' "$p" "$r1" "$r2" "$r3"
    read -r n1 n2 n3 <<< "$(need_of "$p")"
    if ! vector_le "$r1" "$r2" "$r3" "$n1" "$n2" "$n3"; then
        printf 'Respinsă imediat: cererea depășește need-ul procesului.\n'
        return 1
    fi
    if ! vector_le "$r1" "$r2" "$r3" "${AVAILABLE[0]}" "${AVAILABLE[1]}" "${AVAILABLE[2]}"; then
        printf 'Respinsă imediat: resurse insuficiente disponibile chiar acum.\n'
        return 1
    fi

    AVAILABLE[0]=$(( AVAILABLE[0] - r1 ))
    AVAILABLE[1]=$(( AVAILABLE[1] - r2 ))
    AVAILABLE[2]=$(( AVAILABLE[2] - r3 ))

    read -r a1 a2 a3 <<< "${ALLOC[$p]}"
    ALLOC[$p]="$((a1+r1)) $((a2+r2)) $((a3+r3))"

    if seq=$(safe_sequence); then
        printf 'Cererea poate fi acordată. Sistemul rămâne sigur. Secvență sigură: %s\n' "$seq"
        return 0
    fi

    printf 'Cererea NU trebuie acordată: sistemul ar deveni nesigur.\n'
    return 1
}

printf "Demo: Banker's Algorithm pe exemplul clasic cu 5 procese și 3 resurse.\n\n"
reset_state
print_state

reset_state
apply_request_and_test 1 1 0 2 || true

reset_state
apply_request_and_test 4 3 3 0 || true
