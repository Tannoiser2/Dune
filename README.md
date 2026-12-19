# Dune: Imperium

Versione digitale non ufficiale del gioco base di *Dune: Imperium*, in Godot 4.7, con il materiale dell'edizione italiana.

- **Solitario** contro due Rivali guidati dal mazzo della Casa di Hagal, con i quattro livelli di difficoltà del regolamento.
- **Stesso schermo** per 2-4 giocatori (in due c'è la Casa di Hagal come terzo incomodo).
- **Tavolo sulla TV con i telefoni**: la TV mostra il tabellone in 2D, ogni giocatore entra con il QR code e gioca dal telefono (mano, Intrighi, scelte).
- **Partita online**: chi ospita crea la stanza e gioca dal suo schermo; gli altri (fino a 3) entrano con il codice di 4 lettere dal gioco completo, ognuno sul proprio computer o tablet. Lo stato passa da Firebase (`dune/rooms`).
- Tabellone **3D** con pan, zoom e rotazione anche con le dita; pulsante per la vista 2D.
- Salvataggio automatico nel browser e su Firebase (`dune/salvataggi`); le stanze stanno in `dune/rooms`.

## Cartelle

- `scripts/dati.gd`: caselle, carte, Leader, Conflitti, mazzo Hagal.
- `scripts/motore.gd`: le regole. Lo stato è un dizionario che si salva in JSON.
- `scripts/main.gd`, `scripts/tavolo.gd`, `scripts/ui.gd`: interfaccia e tabellone.
- `web/`: pagina di avvio, ponte con Firebase e pagina dei telefoni.
- `tests/sim.gd`: partite automatiche; `tests/foto.gd`: fotografie dell'interfaccia.
- `tools/controlla_glifi.py`: controlla che ogni carattere dei testi esista nei font.

## Pubblicazione

Non parte a ogni modifica: Actions, *Pubblica*, *Run workflow*, oppure un commit con `[pubblica]` nel messaggio.

## Espansioni e varianti

Ascesa di Ix, Immortalità e Bloodlines (nella forma prevista per il gioco base, con il Modulo Tecnologia e la Leader Kota Odax) si accendono dal menu, o con `?ix=1&imm=1&bl=1&blt=1` nell'indirizzo. Le loro carte hanno il testo italiano dentro l'immagine: gli strumenti che lo riscrivono a partire dagli originali inglesi sono in `tools/ita` (traduzioni in `man_*.txt`).

Dal menu si sceglie anche il traguardo: 10 Punti Vittoria, 11 (variante dei solitari) oppure il Modo Epico di Ascesa di Ix a 12 punti.

La partita si riprende dal menu sullo stesso browser, oppure da un altro dispositivo con il codice di 6 lettere mostrato nella finestra Menu (salvataggio in `dune/campagne`).

## Giocatori IA

Nel solitario si può giocare contro i Rivali della Casa di Hagal oppure contro 1, 2 o 3 giocatori IA, che usano le stesse regole, carte e azioni di un giocatore vero. Nella partita sullo stesso schermo ogni posto può essere «Umano» o «IA»; nelle stanze con i telefoni e online il pulsante «Giocatori IA» riempie i posti liberi. Vale per il gioco base con le espansioni e per Uprising. Come ragiona l'IA e da dove vengono i suoi criteri: `docs/strategie_ia.md`.

L'IA prova ogni mossa su copie della partita con le carte coperte rimescolate, gioca le migliori fino alla fine del round e tiene conto anche del danno che fa agli avversari, pesato su chi è in testa e sulla strategia che ciascuno sta seguendo (Conflitti, influenza, risorse, mazzo, spie e vermi), ricavata da quello che ha fatto finora.

**Commenti.** Ogni giocatore IA ha un carattere a caso, diverso dagli altri: il piagnucolone (si lamenta delle carte pescate e di tutto), l'aggressivo (maltratta e infierisce quando vince le battaglie), l'ironico, il sadico, il calcolatore (freddo, parla di probabilità) e il fanatico (mistico del deserto). Commentano Conflitti, Alleanze prese e rubate, sorpassi, chi sta per vincere, acquisti, colpi speciali (spie, vermi, contratti, tecnologie, Corazzate, Sardaukar), la mano pescata a inizio round, la fine della partita e le mosse degli umani: una mossa molto peggiore delle alternative viene presa in giro, una mossa ottima riceve un complimento a denti stretti. Ogni carattere ha circa 220 frasi su 25 situazioni, più aperture e chiuse proprie: oltre 40.000 combinazioni a testa, senza ripetere una frase finché ce ne sono di nuove. Le frasi compaiono in un fumetto sul tabellone e nel diario (in oro); le calcola chi ospita, quindi le vedono anche i telefoni. Testi in `scripts/frasi.gd`, regole in `scripts/cronaca.gd`; `tests/cronaca_prova.gd` stampa i commenti di una partita.

## Uprising

Dal menu (o con `?up=1` nell'indirizzo) si sceglie *Dune: Imperium – Uprising*, con il suo tabellone, le sue carte e i suoi Leader, tutto in italiano. Stesse modalità: solitario contro due Rivali (mazzo Hagal di Uprising, quattro difficoltà), stesso schermo, TV con i telefoni e partita online.

- Spie e posti di osservazione (infiltrarsi, raccogliere informazioni), vermi delle sabbie con gli Uncini e il Muro Scudo, Gran Consiglio, Maestro di Scherma.
- Icone di battaglia e Obiettivi: due carte con la stessa icona danno 1 Punto Vittoria.
- Modulo CHOAM facoltativo (`?choam=1`): contratti, carte CHOAM e Shaddam Corrino IV.
- Modulo Tecnologia di Bloodlines facoltativo (`?blt=1`): Ambasciata Ixiana accanto al tabellone, Ambasciatrice Ixiana, due Intrighi e tre pile di tessere, comprese le sei che usano spie, contratti e icone di battaglia (Droni Spia, Analisi Avanzata dei Dati, Armi Proibite, Panottico, Flotta di Ornitotteri, Trasporti CHOAM, quest'ultima solo con il modulo CHOAM). Nel solitario i Rivali hanno le 4 carte Hagal *Acquisire Tecnologia*. Le due tessere dei Comandanti Sardaukar entrano solo con Bloodlines.
- Ascesa di Ix, Immortalità e Bloodlines si accendono anche in Uprising (`?up=1&ix=1&imm=1&bl=1`), con le regole ufficiali per combinarle: la plancia CHOAM di Ix copre metà del tabellone di Uprising (Spedizioni Interstellari e Contrabbando con il loro posto di osservazione, Negoziato e Cantiere sulla plancia di Ix), corazzate e negoziatori, contratti di Ix; la Stazione di Ricerca di Immortalità sopra quella di Uprising, Bene Tleilax ed esemplari; Comandanti Sardaukar sulle caselle indicate dal regolamento, abilità (compresa *Feroce*), Sietch di Tuek con Esmar Tuek e il materiale di Bloodlines fatto per Uprising: 10 carte Impero (4 della CHOAM), 6 Intrighi, 2 Conflitti, 8 contratti, i Leader Conte Hasimir Fenring, Gaius Helen Mohiam e Liet Kynes, 6 carte Rivale e la carta Navigazione con la Spia. I mazzi Hagal si cambiano come dice il regolamento.
- Pedine sul tabellone: Muro Scudo, Uncini da Creatore, segnalini di alleanza e di forza.
- I vermi delle sabbie sul tabellone 3D sono una miniatura fatta con Meshy (`assets/modelli/meshy_verme.obj`).
- Le regole stanno in `scripts/motore_up.gd` (estende `motore.gd`), i dati in `scripts/dati_up.gd`; `tests/sim_up.gd` gioca partite automatiche.
- La grafica italiana si rifà dagli originali inglesi con `tools/ita/up_ita.py` (carte), `tab_ita.py` (tabellone), `dorsi_ita.py` (dorsi) e `aiuto_up.py` (scheda Come si gioca); traduzioni in `man_up.txt` e `up_trad.txt`.

## Da fare

- Niente di aperto.
