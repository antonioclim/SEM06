#!/usr/bin/env bash
# Seminarul 6 — comenzi minute cu minute
# Acest fişier este un aide-mémoire pentru instructor.
# Nu este gândit să fie rulat cap-coadă fără intervenţie, deoarece
# unele etape cer acţiuni manuale (de exemplu Ctrl+Z) sau comentariu oral.

# 0–3 min: setup
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh
pwd
ls -1

# 3–8 min: job control
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
# AICI: apasă Ctrl+Z manual
jobs -l
bg %1
jobs -l
kill %1
wait %1

# 9–12 min: dining philosophers
bash 02_dining_philosophers_safe.sh
PHILOSOPHERS=6 bash 02_dining_philosophers_safe.sh

# 13–16 min: sleeping barber
bash 03_sleeping_barber.sh
CHAIRS=1 bash 03_sleeping_barber.sh

# 17–20 min: producer-consumer
bash 04_producer_consumer_buffer.sh
CAPACITY=1 bash 04_producer_consumer_buffer.sh

# 22–25 min: readers-writers
bash 05_readers_writers.sh

# 26–33 min: deadlock şi prevenire
bash 06_deadlock_live.sh
bash 07_deadlock_avoid_by_order.sh

# 34–38 min: Banker
bash 08_banker_safe_check.sh

# 38–40 min: bonus nice / priority
bash 90_bonus_priority_hog.sh 6 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 6 nice10 &
jobs -l
# opţional: inspectează PID-urile de mai sus
# ps -o pid,ppid,ni,stat,etime,pcpu,args -p <PID1>,<PID2>

# Variantă scurtă 30–32 min
# bash 01_job_control_task.sh 20 1 demo1 &
# jobs -l
# fg %1
# Ctrl+Z
# bg %1
# kill %1
# wait %1
# bash 02_dining_philosophers_safe.sh
# CAPACITY=1 bash 04_producer_consumer_buffer.sh
# bash 06_deadlock_live.sh
# bash 07_deadlock_avoid_by_order.sh
# bash 08_banker_safe_check.sh
