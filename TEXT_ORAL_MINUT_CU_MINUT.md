# Seminarul 6 — text oral cursiv, minut cu minut
## Sincronizare, semafoare, deadlock-uri, job control şi aplicaţii reale

Acest document este scris pentru a putea fi rostit aproape literal la clasă. Comenzile sunt separate clar, astfel încât să poată fi copiate direct în terminal. Seminarul este gândit pentru `30–45` de minute, pe `sop.ase.ro`, prin PuTTY, portul `1001`, fără `sudo`, cu mulţi studenţi conectaţi simultan pe acelaşi cont.

**Observaţie practică importantă.** Scripturile din kit îşi creează singure directoare temporare distincte în `/tmp`, tocmai ca să nu se încurce unii pe alţii atunci când toţi folosesc acelaşi utilizator.

**Cum foloseşti acest text.**  
- Citeşti aproape literal pasajele de la „Ce spui”.  
- Rulezi comenzile exact din blocurile de cod.  
- Pui întrebările scurte marcate cu „Întrebare către studenţi”.  
- Dacă timpul se comprimă, sari peste segmentele marcate „poţi tăia aici”.

---

## 0:00–2:00 — intrarea în seminar şi regulile jocului

### Ce spui

„Astăzi nu facem doar definiţii despre concurenţă şi sincronizare. Le vedem efectiv: procese care rulează în paralel, procese care aşteaptă, procese care se suspendă şi procese care se blochează unele pe altele.”

„Important este şi mediul în care lucrăm. Suntem toţi conectaţi prin PuTTY la acelaşi server Linux, fără drepturi de administrator, şi chiar cu acelaşi utilizator. Asta înseamnă că exemplele trebuie să fie curate, controlate şi reproductibile în spaţiul utilizatorului.”

„Tot ce vedem astăzi există şi în sisteme reale: în Linux, în Windows, în baze de date, în servere web, în aplicaţii grafice şi în servicii de reţea.”

### Comenzi

```bash
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh
pwd
ls -1
```

### Întrebare către studenţi

„Care este diferenţa dintre a rula mai multe procese şi a le coordona corect?”

---

## 2:00–3:00 — fixarea vocabularului minim

### Ce spui

„Vă rog să reţinem de la început patru cuvinte. Primul: **concurenţă** — mai multe activităţi sunt active şi trebuie coordonate. Al doilea: **secţiune critică** — o porţiune de cod în care accesul simultan poate strica starea. Al treilea: **resursă** — ceva finit şi disputat. Al patrulea: **sincronizare** — regulile prin care controlăm accesul la acea resursă.”

„În multe manuale o să vedeţi termenii lock, mutex, semafor, monitor. Astăzi nu îi tratăm ca vocabular abstract, ci îi legăm imediat de efecte observabile.”

### Ce notezi foarte scurt la tablă

- concurenţă ≠ haos  
- secţiune critică  
- resursă finită  
- sincronizare

---

## 3:00–4:00 — intrarea prin shell: foreground şi background

### Ce spui

„Încep deliberat cu shell-ul, pentru că este cea mai simplă cale de a vedea că un proces nu este doar ceva care porneşte şi se termină, ci ceva ce putem controla. În Unix şi Linux, shell-ul are noţiuni foarte puternice de foreground şi background.”

„Foreground înseamnă: procesul ocupă terminalul curent şi primeşte semnalele tastaturii. Background înseamnă: procesul continuă să ruleze, dar promptul revine imediat.”

### Comenzi

```bash
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
```

### Ce spui imediat după output

„Semnul `&` nu înseamnă magie şi nici thread-uri. În acest context înseamnă foarte concret: rulează comanda în fundal şi dă-mi promptul înapoi.”

---

## 4:00–5:00 — readucerea procesului în prim-plan

### Ce spui

„Acum readuc procesul în prim-plan, tocmai ca să arăt că foreground şi background nu sunt două lumi separate; sunt două moduri de administrare ale aceluiaşi job.”

### Comenzi

```bash
fg %1
```

### Ce spui cât rulează

„Observaţi că terminalul este din nou capturat de proces. Acesta este motivul pentru care multe demo-uri practice sunt mai uşor de înţeles dacă începi cu job control: studenţii văd cine controlează terminalul şi cine nu.”

---

## 5:00–6:00 — suspendare, nu terminare

### Ce spui

„Acum fac un lucru esenţial: nu îl omor, ci îl suspend. Suspendarea este o stare intermediară foarte importantă.”

### Acţiune manuală

Apasă `Ctrl+Z`.

### Comenzi după `Ctrl+Z`

```bash
jobs -l
```

### Ce spui

„`Ctrl+Z` trimite în mod obişnuit semnalul `SIGTSTP`. Procesul nu este terminat; este doar oprit temporar. Aceasta este diferenţa dintre *stop* şi *kill*.”

„În `jobs -l`, shell-ul ne arată job-ul şi starea lui. Aici se vede foarte frumos de ce spunem că un sistem de operare nu doar execută procese, ci şi administrează stări de execuţie.”

---

## 6:00–7:00 — reluare în background şi finalizare controlată

### Ce spui

„Acum îl reiau în fundal. Asta este foarte util în practică atunci când un proces a fost pornit în prim-plan, dar nu mai vreau să ţină terminalul ocupat.”

### Comenzi

```bash
bg %1
jobs -l
kill %1
wait %1
```

### Ce spui

„`bg` reia procesul suspendat în fundal. `kill` trimite implicit `SIGTERM`, adică o cerere politicoasă de terminare. `wait` îi spune shell-ului: nu încheia încă acest fir logic; aşteaptă terminarea job-ului.”

### Ce fixezi didactic

- `&` = porneşte în background  
- `fg` = readuce în foreground  
- `bg` = reia în background  
- `Ctrl+Z` = suspendă, nu ucide  
- `kill` = cere terminarea  
- `wait` = sincronizare în shell

---

## 7:00–8:00 — legătura cu teoria mare a seminarului

### Ce spui

„Deşi aceste comenzi de shell nu sunt ele însele problema semafoarelor, ele ne învaţă ceva fundamental: în sistemele concurente contează enorm cine rulează, cine aşteaptă, cine este suspendat şi cine poate fi reluat.”

„Această intuiţie ne va ajuta imediat când trecem la lock-uri, semafoare şi deadlock.”

### Întrebare către studenţi

„Ce credeţi că este mai periculos într-un sistem real: faptul că două procese există simultan sau faptul că cer aceeaşi resursă în mod incompatibil?”

---

## 8:00–9:00 — mini-punte spre istorie şi aplicaţii

### Ce spui

„Aceste probleme au devenit clasice în anii 1960 şi 1970, când concurenţa reală a început să fie tratată sistematic. Dijkstra, apoi lucrările despre deadlock şi despre monitoare, au formulat exact întrebările pe care le punem şi astăzi: cine poate intra, cine aşteaptă, cum previn blocajul şi cum păstrez consistenţa.”

„În Linux veţi întâlni aceste idei în lock-uri, file locks, cozi, buffer-e şi planificare. În Windows le veţi vedea în mutex-uri, semafoare, critical sections şi SRW locks. În baze de date le vedeţi ca row locks şi deadlock detection.”

---

## 9:00–10:00 — Dining Philosophers: de ce ordinea contează

### Ce spui

„Trecem acum la primul model clasic spectaculos, dar foarte instructiv: filozofii la cină. Fiecare are nevoie de două resurse, nu de una singură. Aici stă frumuseţea exemplului: problema nu este simpla posesie, ci posesia simultană a două resurse.”

### Comenzi

```bash
bash 02_dining_philosophers_safe.sh
```

### Ce spui cât rulează

„Observaţi formularea din output: fiecare filozof cere mai întâi una dintre furculiţe şi apoi pe cealaltă. Dar nu le cere arbitrar; le cere într-o ordine globală.”

---

## 10:00–11:00 — explicaţia integrală a ideii

### Ce spui

„O furculiţă joacă aici rolul unei resurse exclusive. Doi filozofi nu o pot folosi simultan. Din acest punct de vedere, fiecare furculiţă poate fi gândită ca un mutex sau ca un semafor binar cu valoare 1.”

„Partea decisivă este regula: fiecare cere mai întâi resursa cu indice mai mic şi apoi resursa cu indice mai mare. Prin această convenţie aparent banală, distrugem posibilitatea unui cerc de aşteptare.”

### Ce fixezi

- resursă exclusivă  
- două resurse per proces  
- ordine globală  
- fără `circular wait`

---

## 11:00–12:00 — varianta mai spectaculoasă

### Ce spui

„Hai să mărim puţin spectacolul: punem încă un filozof. Nu schimbăm ideea, dar facem topologia mai vizibilă.”

### Comenzi

```bash
PHILOSOPHERS=6 bash 02_dining_philosophers_safe.sh
```

### Ce spui

„Important este că putem avea aşteptare. Aşteptarea nu dispare. Ce dispare este cercul fatal în care fiecare ţine ceva şi aşteaptă ceva ţinut de altul.”

### Întrebare către studenţi

„Care este lecţia mai generală? Că uneori nu schimb resursele, nu schimb numărul proceselor, ci doar regula de cerere.”

---

## 12:00–13:00 — aplicaţii reale ale ordonării globale

### Ce spui

„Exact această regulă apare în cod real. În Linux şi în aplicaţii multi-thread există frecvent reguli de lock ordering: dacă trebuie să iei două lock-uri, le iei mereu în aceeaşi ordine. În baze de date, aceeaşi idee apare când tranzacţiile încearcă să acceseze rânduri sau tabele într-o ordine stabilă.”

„Aceasta este o lecţie foarte puternică pentru studenţi: uneori prevenirea unui deadlock nu înseamnă algoritm complicat, ci disciplină structurală.”

---

## 13:00–14:00 — Sleeping Barber: resursă unică, coadă finită

### Ce spui

„Al doilea model clasic pe care îl folosesc este bărbierul adormit. Nu îl aleg pentru că seamănă cu un restaurant, ci pentru că modelează perfect o resursă unică şi o coadă finită.”

### Comenzi

```bash
bash 03_sleeping_barber.sh
```

### Ce spui cât rulează

„Aici există un singur furnizor de serviciu şi un număr limitat de locuri de aşteptare. Dacă nu mai există locuri, clientul pleacă. Nu este deadlock; este saturare şi pierdere de cereri.”

---

## 14:00–15:00 — varianta spectaculoasă pentru studenţi

### Ce spui

„Acum comprimăm radical sala de aşteptare. Vreau să vedeţi imediat efectul unei capacităţi mici.”

### Comenzi

```bash
CHAIRS=1 bash 03_sleeping_barber.sh
```

### Ce spui

„Acesta este un exemplu excelent pentru a explica un semafor de numărare. Numărul de scaune libere poate fi văzut ca un contor. Dacă există loc, contorul scade. Când locul se eliberează, contorul creşte.”

### Aplicaţie reală pe care o rosteşti

„În servere şi reţele, analogia este directă: backlog-ul de conexiuni, coada de request-uri, pool-ul de conexiuni la baza de date.”

---

## 15:00–16:00 — ce este un semafor de numărare

### Ce spui

„Acesta este momentul în care disting clar două concepte. Un mutex spune, în esenţă, *intră unul singur*. Un semafor de numărare spune *pot intra până la N*, unde N este o cantitate de resurse identice.”

„În notaţia clasică, operaţia `wait` sau `P` scade contorul dacă resursa există, iar `signal` sau `V` îl creşte când resursa se eliberează.”

### Ce notezi succint

- mutex / semafor binar = 0 sau 1  
- counting semaphore = 0, 1, 2, ..., N  
- resurse identice finite

---

## 16:00–17:00 — puntea spre lumea reală

### Ce spui

„Sleeping Barber este excelent pentru că arată un tip de problemă foarte comun în practică: nu neapărat blocaj circular, ci capacitate insuficientă. În producţie, multe sisteme nu ‘mor’ pentru că două thread-uri se blochează reciproc, ci pentru că o coadă, un pool sau un backlog este prea mic.”

„În Windows şi în Linux ideea reapare peste tot: thread pools, socket queues, request queues, print spoolers, pipeline-uri de date.”

### Poţi tăia aici dacă timpul s-a comprimat

Dacă eşti deja la jumătatea superioară a intervalului, poţi sări direct la Producer–Consumer.

---

## 17:00–18:00 — Producer–Consumer: bufferul mărginit

### Ce spui

„Acum intrăm într-un exemplu absolut central: Producer–Consumer. Este unul dintre modelele cele mai importante din sistemele de operare şi din software-ul concurent în general.”

### Comenzi

```bash
bash 04_producer_consumer_buffer.sh
```

### Ce spui cât rulează

„Aici nu avem doar o resursă exclusivă, ci şi un spaţiu intermediar de transfer. Producer-ul pune elemente, consumer-ul le scoate, iar bufferul nu are voie nici să se umple peste limită, nici să fie consumat din gol.”

---

## 18:00–19:00 — formula clasică cu semafoare

### Ce spui

„Modelul clasic are trei mecanisme: `empty`, `full` şi `mutex`. `empty` este un semafor de numărare pentru sloturile libere. `full` este un semafor de numărare pentru sloturile ocupate. `mutex` protejează efectiv secţiunea critică în care bufferul este modificat.”

„Secvenţa standard pentru producer este: `wait(empty)`, `wait(mutex)`, produce, `signal(mutex)`, `signal(full)`. Pentru consumer: `wait(full)`, `wait(mutex)`, consumă, `signal(mutex)`, `signal(empty)`.”

---

## 19:00–20:00 — varianta de efect cu buffer minim

### Ce spui

„Acum reduc bufferul la minimum, ca să se vadă imediat tensiunea sincronizării.”

### Comenzi

```bash
CAPACITY=1 bash 04_producer_consumer_buffer.sh
```

### Ce spui

„Când capacitatea este 1, fiecare întârziere devine vizibilă. Exact aşa arată multe pipeline-uri reale când buffer-ele sunt prea mici sau când etapele nu sunt echilibrate.”

### Aplicaţii reale pe care le rosteşti

„Pachete de reţea, log-uri, streaming audio-video, cozi de procesare, spooler-e de imprimare, pipeline-uri între procese.”

---

## 20:00–21:00 — diferenţa dintre aşteptare normală şi problemă reală

### Ce spui

„Aici este o nuanţă didactică foarte importantă: faptul că producer-ul sau consumer-ul aşteaptă nu este în sine o eroare. Aşteptarea poate fi perfect legitimă şi chiar necesară.”

„Problema apare când aşteptarea duce la pierdere de consistenţă, corupţie de stare, starvation sau deadlock. Nu orice aşteptare este patologică.”

---

## 21:00–22:00 — tranziţia spre acces partajat vs exclusiv

### Ce spui

„Până acum am discutat resurse exclusive şi contoare de resurse. Următorul pas este o problemă subtilă şi foarte practică: situaţia în care citirea poate fi concurentă, dar scrierea trebuie să fie exclusivă.”

---

## 22:00–23:00 — Readers–Writers: shared vs exclusive

### Ce spui

„Aceasta este problema Readers–Writers. Mai mulţi cititori pot coexista, atâta timp cât nimeni nu scrie. Dar un scriitor, când intră, trebuie să fie singur.”

### Comenzi

```bash
bash 05_readers_writers.sh
```

### Ce spui cât rulează

„Observaţi termenii `shared` şi `exclusive`. Aceasta este diferenţa structurală importantă: cititorii sunt compatibili între ei; scriitorul este incompatibil cu toţi ceilalţi.”

---

## 23:00–24:00 — explicaţia lock-urilor shared şi exclusive

### Ce spui

„Aici este foarte util să spun explicit ce înseamnă `flock -s` şi `flock -x`, chiar dacă scriptul face asta intern. `-s` reprezintă un lock partajat: mai mulţi cititori pot intra simultan. `-x` reprezintă un lock exclusiv: cine scrie cere singurătate completă.”

„În Linux ideea există în multe forme, iar în Windows analogul foarte cunoscut este `SRWLOCK`, care are exact această logică de shared/exclusive.”

---

## 24:00–25:00 — starvation versus deadlock

### Ce spui

„Acest exemplu este minunat pentru încă o distincţie. **Deadlock** înseamnă că progresul nu mai este posibil fără intervenţie externă. **Starvation** înseamnă că progresul este posibil în principiu, dar un actor este amânat la nesfârşit de o politică nedreaptă.”

„Readers–Writers este ideal pentru a explica faptul că nu orice problemă de sincronizare este deadlock.”

### Întrebare către studenţi

„Dacă tot intră cititori noi, ce riscăm să păţească scriitorul?”

---

## 25:00–26:00 — fixarea conexiunilor cu lumea reală

### Ce spui

„În baze de date, în structuri de cache, în tabele de configurare şi în servere multi-thread, această problemă apare constant. Citirea este frecventă şi poate fi tolerată concurent; scrierea este rară, dar cere exclusivitate.”

„Acesta este şi locul bun să le spunem clar studenţilor că sincronizarea înseamnă nu doar corectitudine, ci şi politică de fairness.”

### Poţi tăia aici dacă ai doar 30–32 de minute

Dacă timpul este foarte scurt, treci direct la deadlock live şi apoi la prevenire + Banker.

---

## 26:00–27:00 — deadlock live: intrarea în momentul central

### Ce spui

„Acum facem demonstraţia centrală a seminarului: producem intenţionat un deadlock controlat. Vreau să vedeţi nu doar definiţia, ci simptomul.”

### Comenzi

```bash
bash 06_deadlock_live.sh
```

### Ce spui cât rulează

„Un proces ia `R1` şi apoi cere `R2`. Celălalt ia `R2` şi apoi cere `R1`. Dacă fiecare apucă prima resursă înainte ca celălalt să o ceară pe a doua, ajungem exact în cercul fatal.”

---

## 27:00–28:00 — cele patru condiţii Coffman, pe viu

### Ce spui

„Acum scriu explicit cele patru condiţii Coffman. Prima: **mutual exclusion** — resursele nu sunt liber partajabile. A doua: **hold and wait** — fiecare proces ţine deja ceva şi mai cere ceva. A treia: **no preemption** — resursa nu este smulsă forţat. A patra: **circular wait** — există un cerc de dependenţe.”

„Deadlock-ul apare când toate cele patru sunt adevărate simultan.”

### Ce notezi la tablă

1. mutual exclusion  
2. hold and wait  
3. no preemption  
4. circular wait

---

## 28:00–29:00 — citirea output-ului şi interpretarea corectă

### Ce spui

„Observaţi ce este important în output: ambele procese sunt încă active, fiecare a luat o resursă şi fiecare o aşteaptă pe cealaltă. Acesta nu este doar un program lent; este o configuraţie în care progresul nu mai apare de la sine.”

„Foarte important pentru studenţi: deadlock nu înseamnă ‘merge greu’, ci ‘nu mai există cale de progres fără intervenţie externă’.”

---

## 29:00–30:00 — analogii reale

### Ce spui

„În baze de date, aceasta este situaţia a două tranzacţii care ţin row locks diferite şi fiecare o aşteaptă pe cealaltă. În Linux sau Windows, situaţia este analogă cu două thread-uri care iau mutex-uri în ordine diferită. În aplicaţii grafice, se poate transforma într-un blocaj între thread-ul de UI şi un worker thread care aşteaptă răspunsul exact de la UI.”

„Acesta este motivul pentru care problema nu este deloc ‘de manual’, ci extrem de practică.”

---

## 30:00–31:00 — contrastul imediat: aceeaşi lume, altă regulă

### Ce spui

„Acum fac imediat contrastul didactic cel mai important din tot seminarul. Păstrez practic aceleaşi resurse, dar schimb doar regula de cerere.”

### Comenzi

```bash
bash 07_deadlock_avoid_by_order.sh
```

### Ce spui cât rulează

„Ambii actori cer mai întâi `R1` şi abia apoi `R2`. Asta înseamnă că poate exista aşteptare, dar nu mai poate exista cerc de aşteptare.”

---

## 31:00–32:00 — de ce a dispărut deadlock-ul

### Ce spui

„Acesta este unul dintre cele mai elegante momente ale seminarului. Nu am mărit hardware-ul. Nu am redus numărul de procese. Nu am introdus un algoritm spectaculos. Am schimbat doar disciplina de acces.”

„Am distrus condiţia `circular wait`, deci deadlock-ul nu mai poate apărea în această topologie.”

---

## 32:00–33:00 — recapitulare între prevenire şi evitare

### Ce spui

„Aici fixez o distincţie pe care studenţii o confundă frecvent. **Prevenirea** deadlock-ului înseamnă că rup structural una dintre condiţiile necesare. Aici tocmai am rupt `circular wait`.”

„În câteva zeci de secunde vom vedea altceva: **evitarea** deadlock-ului. Acolo nu schimb regula structurală, ci verific dacă o cerere păstrează sistemul într-o stare sigură.”

---

## 33:00–34:00 — puntea spre Banker

### Ce spui

„Această diferenţă este foarte importantă. Prevenirea spune: fac imposibilă apariţia unei structuri periculoase. Evitarea spune: analizez fiecare cerere şi o aprob doar dacă sistemul rămâne sigur după acordare.”

---

## 34:00–35:00 — Banker’s Algorithm: ideea mare

### Ce spui

„Acum intrăm în Banker. Acesta nu ‘desface’ un deadlock deja instalat. Banker este un paznic de la intrare: decide dacă o cerere de resurse poate fi acceptată fără a împinge sistemul într-o stare nesigură.”

### Comenzi

```bash
bash 08_banker_safe_check.sh
```

### Ce spui cât rulează

„Cuvintele-cheie sunt `Available`, `Allocation`, `Max` şi `Need`, unde `Need = Max - Allocation`.”

---

## 35:00–36:00 — stare sigură versus stare nesigură

### Ce spui

„O **stare sigură** înseamnă că există cel puţin o ordine în care procesele pot termina toate. O **stare nesigură** nu înseamnă încă deadlock, dar înseamnă că nu mai pot garanta finalizarea tuturor.”

„Prin urmare, Banker este o strategie de evitare: simulez acordarea, verific dacă mai există o secvenţă sigură şi abia apoi aprob sau resping.”

---

## 36:00–37:00 — de ce este util pedagogic

### Ce spui

„Foarte mulţi studenţi spun intuitiv: ‘dacă resursele există acum, de ce să nu le dau?’ Banker răspunde matur la această întrebare: pentru că nu mă interesează doar prezentul imediat, ci şi dacă sistemul rămâne guvernabil după decizie.”

„Aceasta este diferenţa dintre o decizie locală şi una sistemică.”

---

## 37:00–38:00 — fixarea celor trei familii de soluţii

### Ce spui

„Acum sintetizez tot seminarul în trei familii de idei. Unu: **prevenire** — rup o condiţie structurală, de exemplu ordinea globală a lock-urilor. Doi: **evitare** — aprob doar cereri care păstrează starea sigură, cum face Banker. Trei: **detecţie şi recuperare** — las problema să apară, o detectez şi apoi recuperez, de pildă prin rollback sau terminarea unui proces.”

„Acestea sunt trei moduri diferite de a gândi aceeaşi clasă de fenomene.”

---

## 38:00–39:00 — bonus scurt: priorităţi şi nice

### Ce spui

„Dacă mai avem câteva minute, adaug o punte spre scheduling şi fairness: prioritatea CPU. Nu rezolvă deadlock-ul, dar influenţează cine primeşte timp de procesor şi cum poate apărea starvation.”

### Comenzi

```bash
bash 90_bonus_priority_hog.sh 6 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 6 nice10 &
jobs -l
```

### Comenzi opţionale pentru inspecţie

```bash
ps -o pid,ppid,ni,stat,etime,pcpu,args -p <PID1>,<PID2>
```

### Ce spui

„În Linux, un `nice` mai mare înseamnă, în mod simplificat, un proces mai ‘politicos’, deci cu prioritate mai mică în time-sharing. Fără privilegii administrative putem de regulă doar să creştem valoarea `nice`, nu să o scădem arbitrar.”

---

## 39:00–40:00 — priority inversion şi limita priorităţilor

### Ce spui

„Aici fac o observaţie foarte importantă: priorităţile nu rezolvă conflictele de acces la resurse. Dacă un proces important aşteaptă un lock ţinut de un proces mai puţin important, putem ajunge la **priority inversion**.”

„De aceea, scheduling-ul şi sincronizarea sunt legate, dar nu sunt acelaşi lucru.”

### Poţi tăia aici dacă eşti deja la finalul timpului

Segmentul despre `nice` este bonus. Miezul seminarului rămâne intact fără el.

---

## 40:00–41:00 — recapitulare mare, într-o singură hartă

### Ce spui

„Vreau să vedeţi seminarul ca pe o hartă coerentă. Job control ne-a învăţat stările de execuţie şi controlul proceselor. Dining Philosophers ne-a arătat prevenirea prin ordine globală. Sleeping Barber ne-a arătat resursă unică şi coadă finită. Producer–Consumer ne-a arătat bufferul mărginit. Readers–Writers ne-a arătat shared versus exclusive. Deadlock live ne-a arătat cele patru condiţii. Banker ne-a arătat evitarea prin stare sigură.”

„Aceasta este, în esenţă, gramatica seminarului 6.”

---

## 41:00–42:00 — formulările finale pe care le rosteşti aproape textual

### Ce spui

„Nu orice aşteptare este deadlock.”

„Deadlock-ul cere structură: mutual exclusion, hold and wait, no preemption şi circular wait.”

„Poate exista aşteptare fără blocaj circular.”

„Starvation înseamnă nedreptate repetată, nu imposibilitate logică absolută.”

„Un mutex controlează exclusivitatea; un semafor de numărare modelează resurse finite.”

---

## 42:00–43:00 — Linux, Windows şi baze de date într-o propoziţie fiecare

### Ce spui

„În Linux, ideile acestea trăiesc în lock-uri, `flock`, `pthread_mutex`, futex-uri, cozi, buffer-e şi politici de scheduling.”

„În Windows, apar în mutex-uri, semafoare, critical sections, event-uri şi SRW locks.”

„În baze de date, le vedeţi ca row locks, table locks, deadlock detection, rollback şi reguli de ordonare a accesului.”

---

## 43:00–44:00 — închiderea conceptuală

### Ce spui

„Dacă ar trebui să păstraţi o singură idee după seminarul de astăzi, aceea este aceasta: concurenţa nu este doar ‘mai multe lucruri deodată’, ci administrarea disciplinată a accesului la resurse finite.”

„În momentul în care ştiţi cine intră, cine aşteaptă, în ce ordine cere şi ce politică de fairness folosiţi, aţi înţeles deja miezul practic al sincronizării.”

---

## 44:00–45:00 — întrebări de ieşire

### Ce spui

„Vă las cu trei întrebări scurte. Unu: ce condiţie aţi rupe ca să preveniţi un deadlock? Doi: ce diferenţă este între prevenire şi evitare? Trei: daţi-mi un exemplu real, din Linux, Windows sau baze de date, care seamănă cu unul dintre modelele de azi.”

---

# Variante scurte de urgenţă

## Dacă trebuie să închei în 30–32 de minute

Păstrează doar această ordine:

```bash
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh

bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
# apasă Ctrl+Z
bg %1
kill %1
wait %1

bash 02_dining_philosophers_safe.sh
CAPACITY=1 bash 04_producer_consumer_buffer.sh
bash 06_deadlock_live.sh
bash 07_deadlock_avoid_by_order.sh
bash 08_banker_safe_check.sh
```

În această variantă, accentul oral cade pe:
- controlul proceselor;
- ordonarea resurselor;
- semafoare de numărare în Producer–Consumer;
- cele 4 condiţii Coffman;
- prevenire versus evitare.

---

# Comenzile complete, grupate pentru copy-paste

## Setup

```bash
cd "$HOME/seminar6_sop_kit"
chmod +x *.sh lib/*.sh
pwd
ls -1
```

## Job control

```bash
bash 01_job_control_task.sh 20 1 demo1 &
jobs -l
fg %1
```

Apoi manual: `Ctrl+Z`

```bash
jobs -l
bg %1
jobs -l
kill %1
wait %1
```

## Dining Philosophers

```bash
bash 02_dining_philosophers_safe.sh
PHILOSOPHERS=6 bash 02_dining_philosophers_safe.sh
```

## Sleeping Barber

```bash
bash 03_sleeping_barber.sh
CHAIRS=1 bash 03_sleeping_barber.sh
```

## Producer–Consumer

```bash
bash 04_producer_consumer_buffer.sh
CAPACITY=1 bash 04_producer_consumer_buffer.sh
```

## Readers–Writers

```bash
bash 05_readers_writers.sh
```

## Deadlock live şi prevenire

```bash
bash 06_deadlock_live.sh
bash 07_deadlock_avoid_by_order.sh
```

## Banker

```bash
bash 08_banker_safe_check.sh
```

## Bonus nice / priority

```bash
bash 90_bonus_priority_hog.sh 6 normal &
nice -n 10 bash 90_bonus_priority_hog.sh 6 nice10 &
jobs -l
```

---

# Micro-glosar oral, foarte util în seminar

- **Foreground**: procesul care ocupă terminalul şi primeşte semnalele tastaturii.
- **Background**: procesul care continuă să ruleze, dar nu mai ocupă promptul.
- **Lock / mutex**: mecanism de exclusivitate pentru secţiunea critică.
- **Semafor binar**: semafor cu două stări utile, apropiat de un mutex.
- **Semafor de numărare**: contor de resurse identice disponibile.
- **Deadlock**: configuraţie în care progresul nu mai este posibil fără intervenţie externă.
- **Starvation**: amânare repetată a unui actor, deşi progresul ar fi posibil în principiu.
- **Fairness**: politica prin care distribui şansa de progres între actorii concurenţi.

---

# Referinţe clasice orientative

| Referinţă | DOI |
|---|---|
| Coffman, E. G., Jr., Elphick, M. J., & Shoshani, A. (1971). *System deadlocks*. *ACM Computing Surveys, 3*(2), 67–78. | https://doi.org/10.1145/356586.356588 |
| Dijkstra, E. W. (1965). *Solution of a problem in concurrent programming control*. *Communications of the ACM, 8*(9), 569. | https://doi.org/10.1145/365559.365617 |
| Habermann, A. N. (1969). *Prevention of system deadlocks*. *Communications of the ACM, 12*(7), 373–377, 385. | https://doi.org/10.1145/363156.363160 |
| Hoare, C. A. R. (1974). *Monitors: An operating system structuring concept*. *Communications of the ACM, 17*(10), 549–557. | https://doi.org/10.1145/355620.361161 |
| Lampson, B. W., & Redell, D. D. (1980). *Experience with processes and monitors in Mesa*. *Communications of the ACM, 23*(2), 105–117. | https://doi.org/10.1145/358818.358824 |
