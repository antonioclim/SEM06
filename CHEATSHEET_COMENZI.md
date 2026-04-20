# Comenzi gata de copiat în seminar

## Intrare în directorul kitului

```bash
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh
```

## 1. Job control — `&`, `jobs`, `fg`, `bg`, `Ctrl+Z`, `kill`, `wait`

```bash
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
```

Acum apăsați `Ctrl+Z`, apoi:

```bash
bg %1
jobs -l
kill %1
wait %1
```

## 2. Filosofii la cină

```bash
bash 02_dining_philosophers_safe.sh
```

Variantă spectaculoasă:

```bash
PHILOSOPHERS=6 bash 02_dining_philosophers_safe.sh
```

## 3. Bărbierul adormit

```bash
bash 03_sleeping_barber.sh
```

Variantă spectaculoasă:

```bash
CHAIRS=1 bash 03_sleeping_barber.sh
```

## 4. Producer–Consumer

```bash
bash 04_producer_consumer_buffer.sh
```

Variantă spectaculoasă:

```bash
CAPACITY=1 bash 04_producer_consumer_buffer.sh
```

## 5. Readers–Writers

```bash
bash 05_readers_writers.sh
```

## 6. Deadlock live

```bash
bash 06_deadlock_live.sh
```

## 7. Prevenirea deadlock-ului prin ordine

```bash
bash 07_deadlock_avoid_by_order.sh
```

## 8. Banker

```bash
bash 08_banker_safe_check.sh
```

## 9. Bonus — priorități

```bash
bash 90_bonus_priority_hog.sh 8 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 8 nice10 &
jobs -l
```
