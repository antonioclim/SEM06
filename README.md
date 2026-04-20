# Kit demonstrativ pentru Seminarul 6 — sincronizare, semafoare, deadlock-uri și controlul job-urilor

Acest kit este gândit pentru predare live pe `sop.ase.ro`, prin PuTTY, portul `1001`, fără `sudo`, cu mulți studenți conectați simultan pe același cont. Din acest motiv, fiecare script își creează propriul director temporar în `/tmp`, astfel încât demonstrațiile să nu se calce una pe alta.

## 1. Instalare rapidă pe server

După ce încărcați arhiva pe server:

```bash
cd "$HOME"
unzip seminar6_sop_kit.zip -d seminar6_sop_kit
cd seminar6_sop_kit
chmod +x *.sh lib/*.sh
```

Nu este necesar `sudo`.

## 2. Ordinea recomandată la seminar

### Varianta scurtă: ~30 minute

1. `01_job_control_task.sh` — `&`, `jobs`, `fg`, `bg`, `wait`, `kill`
2. `02_dining_philosophers_safe.sh` — ordonarea resurselor
3. `04_producer_consumer_buffer.sh` — buffer mărginit
4. `06_deadlock_live.sh` — deadlock controlat
5. `07_deadlock_avoid_by_order.sh` — prevenire prin ordine globală
6. `08_banker_safe_check.sh` — evitare prin verificarea stării sigure

### Varianta completă: ~40–45 minute

1. `01_job_control_task.sh`
2. `02_dining_philosophers_safe.sh`
3. `03_sleeping_barber.sh`
4. `04_producer_consumer_buffer.sh`
5. `05_readers_writers.sh`
6. `06_deadlock_live.sh`
7. `07_deadlock_avoid_by_order.sh`
8. `08_banker_safe_check.sh`
9. `90_bonus_priority_hog.sh` — doar dacă rămâne timp

## 3. Timp tipic de rulare

| Script | Timp tipic | Observație didactică |
|---|---:|---|
| `01_job_control_task.sh` | 15 s implicit | de obicei este oprit mai devreme prin `Ctrl+Z`/`kill` |
| `02_dining_philosophers_safe.sh` | ~7 s | excelent pentru introducerea ordinii globale |
| `03_sleeping_barber.sh` | ~7 s | foarte vizual când reduceți `CHAIRS=1` |
| `04_producer_consumer_buffer.sh` | ~7 s | foarte bun cu `CAPACITY=1` |
| `05_readers_writers.sh` | ~4 s | arată clar `shared` vs `exclusive` |
| `06_deadlock_live.sh` | ~4 s | momentul „spectaculos” principal |
| `07_deadlock_avoid_by_order.sh` | ~3 s | contrast imediat cu scriptul 06 |
| `08_banker_safe_check.sh` | <1 s | scurt și teoretic foarte dens |
| `90_bonus_priority_hog.sh` | ~8 s | bonus pentru `nice`/priorități |

## 4. Comenzile-cheie pentru controlul job-urilor

Demo-ul pentru job control nu se face doar din script; se face interactiv în shell:

```bash
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
# apoi apăsați Ctrl+Z
bg %1
jobs -l
kill %1
wait %1
```

### Ce înseamnă

- `&` — rulează comanda în fundal.
- `jobs -l` — arată job-urile shell-ului curent și PID-urile lor.
- `fg %1` — aduce job-ul 1 în prim-plan.
- `Ctrl+Z` — suspendă job-ul curent (`SIGTSTP`), nu îl termină.
- `bg %1` — reia în fundal un job suspendat.
- `kill %1` — trimite implicit `SIGTERM` job-ului.
- `wait %1` — shell-ul așteaptă terminarea job-ului.

## 5. Bonus: priorități fără sudo

Pe server, fără privilegii administrative, puteți **reduce prioritatea** unui proces, nu o puteți crește arbitrar.

Exemplu:

```bash
bash 90_bonus_priority_hog.sh 8 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 8 nice10 &
jobs -l
ps -o pid,ni,etime,pcpu,args -p <PID1>,<PID2>
```

Observația didactică importantă: `nice -n 10` crește valoarea `nice`, deci scade prioritatea CPU a procesului.

## 6. Originea demo-urilor

Vezi fișierul `MAPARE_LA_ARHIVA_ORIGINALA.md`.

## 7. Comenzi gata de copiat

Vezi fișierul `CHEATSHEET_COMENZI.md`.
