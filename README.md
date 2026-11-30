# Dune: Imperium

Versione digitale non ufficiale del gioco base di *Dune: Imperium*, in Godot 4.7, con il materiale dell'edizione italiana.

- **Solitario** contro due Rivali guidati dal mazzo della Casa di Hagal, con i quattro livelli di difficoltà del regolamento.
- **Stesso schermo** per 2-4 giocatori (in due c'è la Casa di Hagal come terzo incomodo).
- **Tavolo sulla TV con i telefoni**: la TV mostra il tabellone in 2D, ogni giocatore entra con il QR code e gioca dal telefono (mano, Intrighi, scelte).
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

## Da fare

Ci sono già Ascesa di Ix, Immortalità e Bloodlines nella forma prevista per il gioco base (si accendono dal menu, o con `?ix=1&imm=1&bl=1` nell'indirizzo). Restano: grafica italiana delle carte delle espansioni (per ora testo italiano sotto la carta) e Uprising.
