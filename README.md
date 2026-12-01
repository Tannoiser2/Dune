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

## Da fare

- Le 6 tessere del Modulo Tecnologia che richiedono spie, contratti o carte di Uprising.
- Uprising.
