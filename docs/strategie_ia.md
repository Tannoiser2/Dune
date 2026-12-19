# Strategie usate dall'IA (Dune: Imperium e Uprising)

L'IA (`scripts/ia.gd`) prova ogni mossa possibile su una copia della partita e finisce la propria fase scegliendo ogni volta la mossa migliore del momento; poi le 12 mosse migliori si giocano fino alla fine del round (Conflitto compreso, con gli avversari che rispondono) su 3 copie diverse e si fa la media. Nelle copie tutto ciò che è nascosto si rimescola: mazzi, mani e Intrighi degli avversari, mazzo dell'Impero, degli Intrighi, dei contratti e della Casa di Hagal, così l'IA non sa che cosa verrà pescato. Ogni decisione ha al massimo 1,5 secondi. La valutazione segue i consigli dei giocatori esperti e del regolamento:

- **Maestro di Scherma e seggio nel Consiglio presto** (entro il round 3-5): valgono molto all'inizio e sempre meno; fino al round 6 i solari valgono di più finché non bastano per comprarli.
- **Acqua** è la risorsa più rara; **guarnigione** tenuta a 2-4 truppe.
- **Mazzo compatto**: le carte comprate tardi valgono meno (girano poche volte); da eliminare sono Pugnale, Dune, Ricognizione e Cercare Alleati (mai l'Anello con Sigillo né la Diplomazia); oltre 18 carte si paga.
- **Alleanze**: puntare a 4 di influenza e restare almeno due passi avanti a chi insegue; togliere un'Alleanza a un avversario vale doppio.
- **Conflitti**: valore atteso delle ricompense di 1°, 2° e 3° posto contro la forza stimata degli altri (chi non ha ancora rivelato può aggiungere spade e truppe); vincere con il margine minimo; in Uprising i vermi raddoppiano le ricompense e l'icona di battaglia del primo posto vale di più se si ha già la gemella scoperta.
- **«Allarme rosso» a 8 PV**: i punti dell'avversario in testa pesano contro, di più quando si avvicina alla fine.
- **Uprising**: Spie sul tabellone, Uncini dei Creatori presi presto, contratti e carte Conflitto scoperte hanno un valore proprio.

Fonti consultate (dicembre 2026):
- Regolamento di Uprising, pagina «Strategy Tips» (Dire Wolf).
- Diari di progettazione di Uprising 2 (vermi, Muro Scudo, icone) e 3 (Spie), news.direwolfdigital.com.
- Zatu, «Dune Imperium Tips & Tricks» (15 consigli).
- so2882.co.uk, «Dune: Imperium — The Complete Guide» (tempi per round; alcuni dati sono imprecisi).
- Discussioni Steam: «Swordmaster: almost mandatory?», «How to beat hard AI».
- BoardGameGeek: guide di cymerdown, Doug Ruff e Cheesable (solo gli estratti visibili nei risultati di ricerca: il sito non si lascia leggere).

Prove (partite automatiche, IA al posto del giocatore contro i due Rivali):
- Contro giocatori che muovono a caso vince sempre.
- Rivali Sardaukar (veterano): circa 4 PV dietro al Rivale migliore in media, nel gioco base e in Uprising; in Uprising vince circa una partita su otto.
- Rivali Mercenario (novizio) in Uprising: circa 2,4 PV dietro in media, vince una partita su quattro.
- La prima versione sembrava più forte (metà delle partite vinte nel gioco base) solo perché, provando le mosse, conosceva l'ordine delle carte della Casa di Hagal e dei mazzi: ora non le vede più.
