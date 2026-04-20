# Seminarul 6 — outline detaliat, demonstrativ și interactiv
## Sincronizare, semafoare, deadlock-uri, job control și aplicații reale

## 1. Contextul de predare

Seminarul este gândit pentru situația în care toți participanții se conectează prin **PuTTY** la serverul `sop.ase.ro`, portul `1001`, cu același utilizator și aceeași parolă, fără drepturi de `sudo`. Consecința practică este foarte importantă: **nu trebuie folosite directoare sau fișiere comune fixe**, pentru că studenții s-ar putea încurca reciproc. Din acest motiv, toate scripturile din kit creează automat directoare temporare unice în `/tmp`.

Această lecție trebuie să funcționeze ca seminar **demonstrativ** și **interactiv**, nu ca prelegere teoretică pură. Ideea centrală este: studenții tastează, văd, opresc, reiau, modifică un parametru și observă imediat efectul.

## 2. Obiective de învățare

La finalul seminarului, studenții ar trebui să poată:

1. să distingă între **concurență**, **paralelism**, **secțiune critică**, **mutex/lock**, **semafor binar**, **semafor de numărare**;
2. să explice diferența dintre **deadlock**, **starvation**, **livelock** și simpla **așteptare**;
3. să folosească în shell-ul Linux noțiunile de **foreground**, **background**, `&`, `jobs`, `fg`, `bg`, `wait`, `kill`;
4. să recunoască cele patru condiții Coffman pentru deadlock;
5. să înțeleagă de ce ordonarea globală a resurselor distruge `circular wait`;
6. să explice de ce Banker's Algorithm nu „rezolvă” un deadlock deja instalat, ci evită intrarea într-o stare nesigură;
7. să lege problemele clasice de situații reale din Linux, Windows, baze de date, rețele, servicii și sisteme interactive.

## 3. Două trasee recomandate

### 3.1. Ruta scurtă — 30 de minute

| Interval | Segment | Script / acțiune | Ideea centrală |
|---|---:|---|---|
| 0–3 min | Intrare | conectare, `cd`, `chmod +x` | regulile jocului și mediul fără sudo |
| 3–8 min | Job control | `01_job_control_task.sh` + comenzi interactive | `&`, `fg`, `bg`, `jobs`, `wait` |
| 8–13 min | Filosofii la cină | `02_dining_philosophers_safe.sh` | ordonarea resurselor |
| 13–18 min | Producer–Consumer | `04_producer_consumer_buffer.sh` | buffer mărginit și așteptare la plin/gol |
| 18–23 min | Deadlock live | `06_deadlock_live.sh` | apariția celor 4 condiții Coffman |
| 23–26 min | Prevenire | `07_deadlock_avoid_by_order.sh` | eliminarea `circular wait` |
| 26–30 min | Evitare | `08_banker_safe_check.sh` | stare sigură vs stare nesigură |

### 3.2. Ruta completă — 40–45 de minute

Se adaugă:

- `03_sleeping_barber.sh` — pentru coadă finită, pierdere de cereri și analogia cu backlog-ul de conexiuni;
- `05_readers_writers.sh` — pentru `shared` versus `exclusive` lock;
- `90_bonus_priority_hog.sh` — dacă rămâne timp, pentru `nice`, priorități și introducerea ideii de `priority inversion`.

## 4. Deschiderea seminarului (0–3 minute)

### Ce tastezi

```bash
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh
pwd
ls -1
```

### Ce spui

„Astăzi nu facem doar definiții. O să vedem procese care pornesc, se blochează, așteaptă, se reiau și uneori se încurcă între ele. Tot ce rulăm este în spațiul utilizatorului, fără `sudo`, deci exact genul de laborator pe care îl puteți reproduce singuri.”

„Foarte important: pentru că suntem toți pe același cont, demo-urile sunt scrise să nu partajeze același director de lucru. Altfel, un deadlock al colegului ar deveni și deadlock-ul vostru didactic.”

### Ce scrii pe tablă

- concurență ≠ paralelism;
- secțiune critică = locul în care simultaneitatea poate strica starea;
- resursă = ceva finit și disputat;
- sincronizare = reguli de acces, nu doar „așteptare”.

---

## 5. Segmentul 1 — controlul job-urilor în shell (3–8 minute)

Acesta este punctul de intrare ideal, pentru că studenții văd imediat diferența dintre „rulez” și „controlez rularea”.

### Ce tastezi

```bash
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
```

În acest moment, lași scriptul să ruleze 2–3 pași în prim-plan, apoi apeși `Ctrl+Z`, după care tastezi:

```bash
bg %1
jobs -l
kill %1
wait %1
```

### Ce spui

„`&` nu înseamnă doar «rulează în paralel»; în shell înseamnă «predă comanda job control-ului și întoarce prompt-ul imediat».”

„`fg` aduce job-ul în prim-plan. `Ctrl+Z` nu îl omoară, ci îl suspendă. `bg` îl reia în fundal. Asta este o formă foarte practică de control al execuției, pe care o veți folosi inclusiv când lansați programe care țin terminalul ocupat.”

### Ce explici punctual

- `&` — pornește comanda în fundal;
- `jobs -l` — afișează job-urile shell-ului curent și PID-urile lor;
- `fg %1` — mută job-ul 1 în foreground;
- `Ctrl+Z` — trimite `SIGTSTP`, adică suspendă;
- `bg %1` — reia un job suspendat în fundal;
- `kill %1` — trimite implicit `SIGTERM`;
- `wait %1` — shell-ul așteaptă terminarea job-ului.

### Moment spectaculos

Le ceri tuturor să pornească simultan același job în fundal și apoi să ruleze `jobs -l`. Pentru prima dată, studenții văd concret că aceeași sesiune de shell poate administra procese multiple, nu doar „o comandă după alta”.

### Legătura cu teoria seminarului

Job control nu este încă problema semafoarelor, dar îi pregătește să înțeleagă că în sistemele concurente contează:

- cine rulează;
- cine așteaptă;
- cine este suspendat;
- cine poate fi reluat.

### Legătura cu Windows

În `cmd.exe` nu există un echivalent direct pentru `fg`/`bg`/`jobs`. În PowerShell există `Start-Job`, `Receive-Job`, `Stop-Job`, dar modelul nu este identic cu job control-ul shell-urilor Unix. În Windows, o mare parte din controlul proceselor se vede practic prin Task Manager, Services, PowerShell jobs sau procese lansate separat cu `Start-Process`.

---

## 6. Segmentul 2 — Dining Philosophers: ordinea globală a resurselor (8–13 minute)

### Ce tastezi

```bash
bash 02_dining_philosophers_safe.sh
```

Variantă de efect:

```bash
PHILOSOPHERS=6 bash 02_dining_philosophers_safe.sh
```

### Ce spui

„Fiecare filozof are nevoie de două resurse, nu de una singură. Exact așa arată multe probleme reale: un proces nu poate continua până nu deține simultan mai multe lucruri.”

„Ideea esențială aici este că toți cer resursele în aceeași ordine globală. Poate exista așteptare, dar nu mai poate apărea cercul fatal.”

### Ce scrii la tablă

- F1 are nevoie de R1 și R2;
- F2 are nevoie de R2 și R3;
- ...
- F5 are nevoie de R5 și R1.

Apoi subliniezi:

**Regulă sigură:** „mai întâi resursa cu indice mai mic, apoi cea cu indice mai mare”.

### Esența teoretică

Aici poți introduce ideea de **mutex** sau **semafor binar**:

- o furculiță nu poate fi folosită simultan de doi filozofi;
- deci accesul la fiecare furculiță este exclusiv;
- dacă toți cer resursele într-o ordine compatibilă, se elimină posibilitatea unui cerc de dependențe.

### De ce este un exemplu bun pentru novici

Este intuitiv, vizual și foarte ușor de mapat pe situații reale:

- două tabele într-o bază de date;
- două fișiere de configurare;
- două subsisteme din kernel;
- două mutex-uri într-o aplicație multi-thread.

### Moment spectaculos

Nu rulezi încă o variantă cu deadlock; doar pui întrebarea: „ce se întâmplă dacă fiecare ia mai întâi furculița din stânga?”. Creezi anticipația pentru demo-ul de deadlock de mai târziu.

---

## 7. Segmentul 3 — Sleeping Barber: resursă unică și coadă finită (13–18 minute, ruta completă)

### Ce tastezi

```bash
bash 03_sleeping_barber.sh
```

Varianta foarte vizuală:

```bash
CHAIRS=1 bash 03_sleeping_barber.sh
```

### Ce spui

„Aici accentul nu cade pe blocaj circular, ci pe faptul că serviciul are capacitate finită. Dacă sala de așteptare este plină, cererile sunt respinse.”

„În lumea reală, multe sisteme nu mor din cauza unui deadlock, ci pentru că au backlog prea mic, pool prea mic sau coadă saturată.”

### Ce scrii la tablă

- 1 server / 1 bărbier;
- `N` locuri de așteptare;
- dacă `waiting == CHAIRS`, cererea pleacă;
- dacă `waiting < CHAIRS`, cererea intră în coadă.

### Esența teoretică

Acesta este un loc excelent să explici **semaforul de numărare**:

- numărul de scaune libere poate fi văzut ca un contor;
- `wait()` scade contorul dacă există loc;
- `signal()` îl crește când un loc se eliberează;
- dacă nu mai există locuri, procesul fie așteaptă, fie este respins, în funcție de politică.

Scriptul folosește `flock` pentru secțiunea critică, dar conceptual problema este una de **counting semaphore**.

### Aplicații reale

- backlog-ul unei conexiuni TCP;
- coada de request-uri într-un web server;
- pool-ul de conexiuni la bază de date;
- coada de ticket-uri într-un call center;
- numărul de sloturi dintr-un executor / thread pool.

### Moment spectaculos

Cu `CHAIRS=1`, studenții văd imediat clienți care pleacă. Este o analogie foarte puternică pentru „server overload”.

---

## 8. Segmentul 4 — Producer–Consumer: bufferul mărginit (13–18 minute în ruta scurtă; 18–23 minute în ruta completă)

### Ce tastezi

```bash
bash 04_producer_consumer_buffer.sh
```

Varianta de efect:

```bash
CAPACITY=1 bash 04_producer_consumer_buffer.sh
```

### Ce spui

„Aici nu mai avem doar o resursă exclusivă, ci un spațiu intermediar de transfer. Problema este dublă: să nu se umple complet și să nu fie gol când consumatorul are nevoie.”

„Aceasta este una dintre cele mai importante forme de sincronizare din practică: exact așa funcționează multe queue-uri, pipe-uri, buffers și pipeline-uri.”

### Ce scrii la tablă

- `empty` = câte sloturi sunt libere;
- `full` = câte sloturi sunt ocupate;
- `mutex` = cine modifică efectiv bufferul.

### Esența teoretică

Aici poți formula foarte clar modelul clasic cu semafoare:

- `empty` — semafor de numărare inițializat cu mărimea bufferului;
- `full` — semafor de numărare inițializat cu 0;
- `mutex` — semafor binar / lock pentru secțiunea critică.

Secvența clasică este:

**Producer:** `wait(empty)`, `wait(mutex)`, produce, `signal(mutex)`, `signal(full)`.

**Consumer:** `wait(full)`, `wait(mutex)`, consumă, `signal(mutex)`, `signal(empty)`.

### Aplicații reale

- tastatură → buffer de input;
- pachete de rețea → captură și analiză;
- log-uri → colectare și procesare;
- print spooler;
- streaming audio/video;
- pipeline-uri între procese.

### Moment spectaculos

Cu `CAPACITY=1`, sincronizarea devine foarte „nervoasă” și vizibilă: orice întârziere a producătorului sau consumatorului se vede imediat în output.

---

## 9. Segmentul 5 — Readers–Writers: acces partajat versus exclusiv (23–27 minute în ruta completă)

### Ce tastezi

```bash
bash 05_readers_writers.sh
```

### Ce spui

„Uneori nu vreau exclusivitate totală. Mai mulți cititori pot coexista, atâta timp cât nimeni nu scrie. Dar când intră scriitorul, el trebuie să fie singur.”

„Aici diferența dintre `shared lock` și `exclusive lock` este esențială.”

### Ce explici

- `flock -s` — lock partajat; mai mulți cititori pot intra;
- `flock -x` — lock exclusiv; scriitorul cere singurătate completă;
- dacă există cititori activi, scriitorul așteaptă;
- în unele politici, dacă tot intră cititori noi, scriitorul poate flămânzi.

### Ce scrii la tablă

- cititorii pot coexista între ei;
- scriitorul exclude pe toată lumea;
- problema reală devine politica de fairness.

### Aplicații reale

- baze de date;
- fișiere de configurare citite frecvent și modificate rar;
- tabele de rutare / cache-uri;
- structuri de date partajate în servere multi-thread.

### Element teoretic important

Aici poți introduce diferența dintre:

- **deadlock** — nimeni nu mai poate avansa;
- **starvation** — un actor poate avansa în principiu, dar este mereu amânat.

Readers–Writers este exemplul ideal pentru a arăta că nu orice problemă de sincronizare este deadlock.

---

## 10. Segmentul 6 — deadlock live: momentul central al seminarului (18–23 minute în ruta scurtă; 27–32 minute în ruta completă)

### Ce tastezi

```bash
bash 06_deadlock_live.sh
```

### Ce spui

„Acum producem intenționat un deadlock real, dar controlat. Fiecare proces ia o resursă și o cere pe cealaltă. După câteva secunde, le vedeți blocate simultan.”

### Ce scrii la tablă: cele patru condiții Coffman

1. **Mutual exclusion** — resursele nu sunt partajabile liber;
2. **Hold and wait** — procesul ține o resursă și așteaptă alta;
3. **No preemption** — nu îi poți smulge resursa în mod arbitrar;
4. **Circular wait** — există un cerc de dependențe.

### Ce subliniezi

Deadlock-ul nu înseamnă „merge greu”, ci „există o configurație în care progresul nu mai este posibil fără intervenție externă”.

### Moment spectaculos

Acesta este momentul cel mai puternic al seminarului: scriptul afișează explicit că ambele procese sunt încă active după câteva secunde și fiecare așteaptă resursa celuilalt. Este foarte important că demo-ul se oprește singur controlat după ilustrarea fenomenului.

### Aplicații reale

- tranzacții DB care așteaptă row locks una de la alta;
- două mutex-uri luate în ordine diferită în Linux sau Windows;
- subsisteme kernel care blochează I/O și callback-uri în ordine incompatibilă;
- aplicații GUI care așteaptă rezultate dintr-un thread care, la rândul lui, așteaptă GUI thread-ul.

---

## 11. Segmentul 7 — prevenirea deadlock-ului prin ordonare globală (23–26 minute în ruta scurtă; 32–35 minute în ruta completă)

### Ce tastezi

```bash
bash 07_deadlock_avoid_by_order.sh
```

### Ce spui

„Observați că resursele sunt aceleași. Procesele sunt aceleași. Singurul lucru schimbat este regula de cerere a resurselor. Și totuși deadlock-ul a dispărut.”

### Ce concluzionezi

Prevenirea deadlock-ului nu cere mereu algoritmi complicați. Uneori este suficientă o regulă globală simplă:

- orice fir cere întâi `R1`, apoi `R2`;
- sau orice lock are un rang;
- lock-urile se iau doar în ordine crescătoare.

### Aplicații reale

- ghiduri de lock ordering în kernel-ul Linux;
- convenții de lock ordering în biblioteci multi-thread;
- aplicații enterprise care cer mereu resursele în aceeași ordine logică.

### Punct de fixare pentru studenți

**Poate exista așteptare, dar nu mai există cerc.** Aceasta este diferența esențială.

---

## 12. Segmentul 8 — Banker’s Algorithm: nu „desface” blocajul, ci evită stările nesigure (26–30 minute în ruta scurtă; 35–39 minute în ruta completă)

### Ce tastezi

```bash
bash 08_banker_safe_check.sh
```

### Ce spui

„Banker nu este pentru după incendiu. Banker este pentru înainte să accepți o cerere. Întrebarea nu este «pot să dau resursele acum?», ci «dacă le dau, mai există o secvență în care toți pot termina?».”

### Ce explici

- **stare sigură**: există cel puțin o secvență de terminare pentru toate procesele;
- **stare nesigură**: nu mai poți garanta că toți vor termina;
- o stare nesigură nu este încă deadlock, dar este periculoasă;
- algoritmul simulează alocarea și verifică posibilitatea de finalizare.

### Ce scrii la tablă

- `Available`
- `Allocation`
- `Max`
- `Need = Max - Allocation`
- „simulez, verific, apoi aprob sau refuz”

### Observația didactică importantă

Mulți studenți confundă:

- **prevenirea** — rup una dintre condițiile structurale;
- **evitarea** — accept doar cererile care păstrează starea sigură;
- **detecția + recuperarea** — las fenomenul să apară și îl rezolv ulterior.

Acest segment este locul ideal pentru a fixa diferența.

---

## 13. Bonus de 3 minute — priorități, `nice`, `renice` și puntea spre priority inversion

### Ce tastezi

```bash
bash 90_bonus_priority_hog.sh 8 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 8 nice10 &
jobs -l
```

Opțional, dacă ai PID-urile:

```bash
ps -o pid,ni,etime,pcpu,args -p <PID1>,<PID2>
```

### Ce spui

„În Linux, fără privilegii administrative, puteți de regulă să faceți un proces mai «politicos», adică să îi scădeți prioritatea CPU prin creșterea valorii `nice`. Nu puteți, în schimb, să îl privilegiați arbitrar.”

### Ce explici

- `nice -n 10` înseamnă prioritate mai mică;
- `renice` poate ajusta un proces deja pornit;
- prioritățile nu rezolvă deadlock-ul;
- prioritățile pot influența latența și pot produce **starvation**;
- în sisteme reale apare și **priority inversion**, când un fir important așteaptă după un lock ținut de unul mai puțin important.

### Legătura cu Linux și Windows

- Linux: `nice`, `renice`, politici de scheduling, mutex-uri, futex-uri, lock ordering;
- Windows: priority classes, thread priorities, mutex-uri, SRW locks, critical sections.

Acest segment trebuie ținut scurt: este mai degrabă o punte spre scheduling și sisteme în timp real decât miezul seminarului 6.

---

## 14. Text scurt pentru istorie și context conceptual

Poți spune aproape textual următoarele:

„Problemele clasice de sincronizare nu sunt povești decorative, ci modele conceptuale. În anii 1960 și 1970, când sistemele de operare au început să gestioneze concurență reală, s-a observat că simpla existență a mai multor procese nu era problema; problema era coordonarea lor în jurul resurselor finite.”

„Dijkstra a pus bazele multor idei de control concurent și a popularizat modelele care au rămas până astăzi în manuale. Apoi, lucrările despre deadlock au formalizat condițiile în care blocajul apare și strategiile prin care îl poți preveni, evita sau detecta.”

„Hoare și alți autori au dus discuția mai departe prin monitoare și structuri de sincronizare mai expresive. De aceea, când vorbim despre Dining Philosophers, Producer–Consumer sau Readers–Writers, vorbim de fapt despre gramatici fundamentale ale concurenței.”

---

## 15. Explicația de fond: lock-uri, mutex-uri, semafoare și ce simulăm în Bash

### 15.1. Ce este un lock / mutex

Un **mutex** sau un lock exclusiv garantează că, într-un anumit moment, doar un singur actor intră în secțiunea critică. În scripturile din kit, `flock -x` joacă exact acest rol.

### 15.2. Ce este un semafor binar

Un **semafor binar** are două stări utile: disponibil sau indisponibil. Poate fi folosit ca mutex, deși conceptual este un mecanism mai general decât un lock simplu.

### 15.3. Ce este un semafor de numărare

Un **counting semaphore** păstrează un contor întreg. El modelează elegant situații precum:

- numărul de locuri libere în sala de așteptare;
- numărul de sloturi libere din buffer;
- numărul de resurse identice disponibile.

Operațiile canonice sunt:

- `wait(P)` — dacă valoarea este pozitivă, o decrementează și continuă; altfel blochează;
- `signal(V)` — incrementează și poate debloca un proces în așteptare.

### 15.4. De ce folosim `flock` în seminar

Pentru că este disponibil uzual pe Linux, nu cere `sudo`, este simplu și produce efecte vizibile rapid în shell. Didactic, el este excelent pentru:

- exclusivitate (`-x`);
- partajare la citire (`-s`);
- eliberare (`-u`).

Dar este bine să le spui clar studenților că `flock` este un **advisory file lock**, nu un semafor POSIX general în sensul clasic al API-urilor de sincronizare.

---

## 16. Aplicații reale: Linux, Windows, baze de date, rețele

### Linux

- `flock` pentru protejarea fișierelor de lock și a job-urilor administrative;
- mutex-uri și RW locks în aplicații `pthread`;
- futex-uri și primitive de sincronizare din spațiul utilizatorului;
- ordine strictă a lock-urilor în cod concurent;
- pipe buffers, socket queues, journaling și logging.

### Windows

- mutex-uri, semafoare, event-uri, critical sections;
- `SRWLOCK` pentru `shared`/`exclusive` access;
- cozi de I/O și sincronizarea dintre thread-uri;
- thread priorities și controlul execuției prin scheduler.

### Baze de date

- row locks și table locks;
- deadlock detection și rollback;
- readers versus writers;
- două tranzacții care cer resurse în ordine diferită.

### Rețele și servere

- accept queue / backlog;
- producer–consumer între captură și procesare;
- pool-uri de conexiuni;
- limitarea concurenței cu semafoare de numărare.

---

## 17. Plan B și depanare live

Dacă serverul este lent sau încărcat, poți face următoarele ajustări fără să strici lecția:

- sari peste `03_sleeping_barber.sh` sau `05_readers_writers.sh` și păstrezi miezul seminarului;
- păstrezi `06` și `07`, pentru că ele livrează contrastul didactic cel mai important;
- dacă un student blochează accidental ceva în shell, îl aduci înapoi prin `Ctrl+C`, `jobs -l`, `kill %job`;
- dacă vrei să păstrezi fișierele demonstrative pentru inspecție, rulezi cu:

```bash
KEEP_DEMO_FILES=1 bash 06_deadlock_live.sh
```

Această setare este utilă dacă vrei să deschizi ulterior fișierele de lock sau să arăți directoarele temporare.

---

## 18. Fraze scurte, gata de folosit în clasă

- „Nu orice așteptare este deadlock.”
- „Deadlock-ul cere structură, nu doar întârziere.”
- „Poate exista așteptare fără blocaj circular.”
- „Starvation înseamnă nedreptate repetată, nu imposibilitate logică absolută.”
- „Banker întreabă dacă sistemul rămâne sigur înainte să aprobe cererea.”
- „`fg` și `bg` nu țin de teoria deadlock-ului, dar îi învață pe studenți să controleze procese reale.”
- „Semafoarele modelează resurse finite; lock-urile modelează exclusivitatea secțiunii critice.”

---

## 19. Referințe (APA 7, cu DOI verificate)

| Referință | DOI |
|---|---|
| Coffman, E. G., Jr., Elphick, M. J., & Shoshani, A. (1971). *System deadlocks*. *ACM Computing Surveys, 3*(2), 67–78. | https://doi.org/10.1145/356586.356588 |
| Dijkstra, E. W. (1965). *Solution of a problem in concurrent programming control*. *Communications of the ACM, 8*(9), 569. | https://doi.org/10.1145/365559.365617 |
| Habermann, A. N. (1969). *Prevention of system deadlocks*. *Communications of the ACM, 12*(7), 373–377, 385. | https://doi.org/10.1145/363156.363160 |
| Hoare, C. A. R. (1974). *Monitors: An operating system structuring concept*. *Communications of the ACM, 17*(10), 549–557. | https://doi.org/10.1145/355620.361161 |
| Lampson, B. W., & Redell, D. D. (1980). *Experience with processes and monitors in Mesa*. *Communications of the ACM, 23*(2), 105–117. | https://doi.org/10.1145/358818.358824 |
| Koning, E., Adams, J. C., & Hazlett, C. (2019). *Visualizing classic synchronization problems*. In *Proceedings of the 50th ACM Technical Symposium on Computer Science Education* (pp. 934–940). | https://doi.org/10.1145/3287324.3287467 |
