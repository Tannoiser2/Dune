// Il telefono del giocatore: entra nella stanza con il QR code, vede la sua mano e decide da qui.
// Il tabellone resta sullo schermo grande (TV, iPad o computer).
import { creaRete, RADICE, unisci } from './rete.js';

const q = new URLSearchParams(location.search);
const app = document.getElementById('app');
const LEADER = [['paul', 'Paul Atreides', 0], ['leto', 'Duca Leto Atreides', 7], ['barone', 'Barone Vladimir Harkonnen', 1], ['rabban', 'Glossu Rabban', 2],
  ['memnon', 'Lord Memnon Thorvald', 3], ['ariana', 'Contessa Ariana Thorvald', 4], ['ilban', 'Conte Ilban Richese', 5], ['helena', 'Helena Richese', 6]];
const img = (cartella, i) => `img/${cartella}/leader_${cartella === 'leader' ? i : String(i).padStart(2, '0')}.webp`;
for (const l of LEADER) l[2] = img('leader', l[2]);
if (q.get('ix')) LEADER.push(['rhombur', 'Principe Rhombur Vernius', img('ix', 2)], ['hundro', 'Visconte Hundro Moritani', img('ix', 5)], ['yuna', 'Principessa Yuna Moritani', img('ix', 0)],
  ['armand', 'Arciduca Armand Ecaz', img('ix', 4)], ['ilesa', 'Ilesa Ecaz', img('ix', 1)], ['tessia', 'Tessia Vernius', img('ix', 3)]);
if (q.get('bl')) LEADER.push(['duncan', 'Duncan Idaho', img('bl', 1)], ['chani_bl', 'Chani', img('bl', 2)], ['piter_bl', 'Piter De Vries', img('bl', 3)],
  ['tuek', 'Esmar Tuek', img('bl', 5)], ['yrkoon', "Timoniere Y'rkoon", img('bl', 4)]);
if (q.get('bl') && q.get('blt')) LEADER.push(['kota', 'Kota Odax di Ix', img('bl', 0)]);
// Uprising: i suoi Leader al posto di quelli del gioco base
if (q.get('up')) {
  LEADER.length = 0;
  LEADER.push(['muaddib', "Muad'Dib", 'img/up/l_muaddib.webp'], ['gurney', 'Gurney Halleck', 'img/up/l_gurney.webp'], ['margot', 'Lady Margot Fenring', 'img/up/l_margot.webp'],
    ['amber', 'Lady Amber Metulli', 'img/up/l_amber.webp'], ['feyd', 'Feyd-Rautha Harkonnen', 'img/up/l_feyd.webp'], ['irulan', 'Principessa Irulan', 'img/up/l_irulan.webp'],
    ['jessica', 'Lady Jessica', 'img/up/l_jessica.webp'], ['staban', 'Staban Tuek', 'img/up/l_staban.webp']);
  if (q.get('choam')) LEADER.push(['shaddam', 'Shaddam Corrino IV', 'img/up/l_shaddam.webp']);
}
const FAZIONI = { imp: 'Imperatore', gilda: 'Gilda', bg: 'Bene Gesserit', fremen: 'Fremen' };
const ICONE = { imp: 'Imperatore', gilda: 'Gilda Spaziale', bg: 'Bene Gesserit', fremen: 'Fremen', land: 'Landsraad', citta: 'Città', spezia: 'Spezia', spia: 'Spia' };

let rete = null;
let uid = '';
let codice = (q.get('s') || '').toUpperCase().slice(0, 4);
let nome = '';
try { nome = localStorage.getItem('dune_nome') || ''; } catch (e) { /* ok */ }
let stato = null;      // ultimo stato arrivato dal tavolo
let dentro = false;
let leader = '';
let cartaScelta = -1;
let inviata = -1;      // numero dello stato a cui ho già risposto
let errore = '';
let grande = '';

function el(tag, attr, figli) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attr || {})) {
    if (k === 'testo') e.textContent = v;
    else if (k === 'tocca') e.addEventListener('click', v);
    else if (k === 'classe') e.className = v;
    else e.setAttribute(k, v);
  }
  for (const f of figli || []) if (f) e.appendChild(f);
  return e;
}

async function entra() {
  errore = '';
  try {
    if (!rete) { rete = creaRete(); uid = await rete.init(); }
    const h = await rete.get(`${RADICE}/${codice}/host`);
    if (!h) { errore = 'La stanza ' + codice + ' non esiste. Controlla il codice sulla TV.'; disegna(); return; }
    try { localStorage.setItem('dune_nome', nome); } catch (e) { /* ok */ }
    await rete.set(`${RADICE}/${codice}/seats/${uid}`, { uid, name: nome.slice(0, 16) || 'Giocatore' });
    dentro = true;
    rete.on(`${RADICE}/${codice}/game`, (v) => {
      const j = unisci(v);
      if (!j) return;
      try { stato = JSON.parse(j); } catch (e) { return; }
      cartaScelta = -1;
      disegna();
    });
  } catch (e) {
    errore = 'Non riesco a collegarmi: ' + (e?.message || e);
  }
  disegna();
}

function manda(k, v) {
  return rete.push(`${RADICE}/${codice}/acts`, { s: uid, k, v: JSON.stringify(v) });
}

function decidi(a) {
  if (!stato || inviata === stato.n) return;
  inviata = stato.n;
  manda('a', { n: stato.n, a });
  disegna();
}

function immagine(src, classe, tocca) {
  return el('img', { src: 'img/' + src.replace(/^img\//, ''), classe: classe || '', loading: 'lazy', tocca: tocca || (() => { grande = src; disegna(); }) });
}

function disegna() {
  app.innerHTML = '';
  if (grande) {
    app.appendChild(el('div', { id: 'grande', tocca: () => { grande = ''; disegna(); } }, [el('img', { src: 'img/' + grande.replace(/^img\//, '') })]));
  }
  app.appendChild(el('h1', { testo: 'DUNE' }));
  if (!dentro) { paginaIngresso(); return; }
  if (!stato) { paginaAttesa(); return; }
  paginaGioco();
}

function paginaIngresso() {
  app.appendChild(el('div', { classe: 'sotto', testo: 'Imperium - la tua mano' }));
  const box = el('div', { classe: 'box' });
  box.appendChild(el('div', { classe: 'titolo', testo: 'Entra nella stanza' }));
  const ic = el('input', { placeholder: 'Codice di 4 lettere', maxlength: '4', value: codice, autocapitalize: 'characters' });
  ic.addEventListener('input', () => { codice = ic.value.toUpperCase(); });
  const inn = el('input', { placeholder: 'Il tuo nome', maxlength: '16', value: nome });
  inn.addEventListener('input', () => { nome = inn.value; });
  box.appendChild(ic);
  box.appendChild(inn);
  box.appendChild(el('button', { testo: 'Entra', tocca: () => { if (codice.length === 4 && nome.trim()) entra(); else { errore = 'Scrivi il codice della stanza e il tuo nome.'; disegna(); } } }));
  if (errore) box.appendChild(el('div', { classe: 'errore', testo: errore }));
  app.appendChild(box);
}

function paginaAttesa() {
  app.appendChild(el('div', { classe: 'sotto', testo: 'Stanza ' + codice + ' - ' + nome }));
  const box = el('div', { classe: 'box' });
  box.appendChild(el('div', { classe: 'titolo', testo: 'Scegli il tuo Leader' }));
  box.appendChild(el('div', { classe: 'piccolo', testo: 'Se non scegli, ne riceverai uno a caso. La partita comincia dalla TV.' }));
  const g = el('div', { classe: 'leader' });
  for (const [id, n, i] of LEADER) {
    g.appendChild(el('img', { src: i, alt: n, classe: leader === id ? 'sel' : '', tocca: () => { leader = id; manda('leader', { id }); disegna(); } }));
  }
  box.appendChild(g);
  app.appendChild(box);
}

function risorsa(n, v) {
  return el('div', { classe: 'ris' }, [el('b', { testo: String(v) }), document.createTextNode(n)]);
}

function paginaGioco() {
  const d = stato;
  const mia = d.mani ? d.mani[uid] : null;
  if (!mia) {
    app.appendChild(el('div', { classe: 'box', testo: 'La partita è già cominciata senza questo telefono. Guarda la TV.' }));
    return;
  }
  const io = d.G[mia.posto];
  app.appendChild(el('div', { classe: 'sotto', testo: `${io.nome} - Round ${d.round} di 10 - ${d.conflitto?.nome || ''}` }));
  // le mie risorse
  const r = el('div', { classe: 'riga' }, [risorsa('PV', io.pv), risorsa('Solari', io.solari), risorsa('Spezia', io.spezia), risorsa('Acqua', io.acqua),
    risorsa('Agenti', io.agenti), risorsa('Guarnigione', io.guarn), risorsa('Conflitto', io.conf)]);
  app.appendChild(el('div', { classe: 'box' }, [r,
    el('div', { classe: 'piccolo', testo: Object.keys(FAZIONI).map((f) => `${FAZIONI[f]} ${io.infl[f]}`).join('   ') })]));
  // la decisione
  const att = d.att;
  const box = el('div', { classe: 'box' });
  if (!att) {
    box.appendChild(el('div', { testo: 'Un momento...' }));
  } else if (att.tipo === 'fine') {
    box.appendChild(el('div', { classe: 'titolo', testo: 'Fine della partita' }));
    att.classifica.forEach((c, i) => box.appendChild(el('div', { testo: `${i + 1}. ${c.nome} - ${c.pv} Punti Vittoria` })));
  } else if (att.tipo === 'aspetta' || att.uid !== uid) {
    box.appendChild(el('div', { testo: 'Tocca a ' + (att.chi || 'un altro giocatore') + '. Guarda il tabellone.' }));
  } else if (inviata === d.n) {
    box.appendChild(el('div', { testo: 'Scelta inviata...' }));
  } else {
    box.className = 'box mio';
    box.appendChild(el('div', { classe: 'titolo', testo: att.titolo }));
    if (att.carte && att.carte.length) {
      const fila = el('div', { classe: 'carte' });
      att.carte.forEach((c, i) => {
        const cl = (i === cartaScelta ? 'sel ' : '') + (c.caselle.length ? '' : 'spenta');
        fila.appendChild(immagine(c.img, cl, () => { cartaScelta = cartaScelta === i ? -1 : i; disegna(); }));
      });
      box.appendChild(fila);
      if (cartaScelta >= 0) {
        const c = att.carte[cartaScelta];
        box.appendChild(el('h2', { testo: c.nome }));
        if (!c.caselle.length) box.appendChild(el('div', { classe: 'piccolo', testo: 'Con questa carta non puoi inviare Agenti adesso.' }));
        for (const k of c.caselle) {
          box.appendChild(el('button', { classe: 'chiaro', testo: `${k.nome} (${ICONE[k.ic]})` + (k.costo ? ` - costo ${k.costo}` : ''), tocca: () => decidi(k.a) }));
        }
        box.appendChild(el('button', { classe: 'chiaro', testo: 'Guarda la carta in grande', tocca: () => { grande = c.img; disegna(); } }));
      } else {
        box.appendChild(el('div', { classe: 'piccolo', testo: 'Tocca una carta per vedere dove puoi inviare un Agente.' }));
      }
    }
    for (const o of att.op) {
      const b = el('button', { testo: o.t, tocca: () => decidi(o.a) });
      box.appendChild(o.img ? el('div', { classe: 'op' }, [immagine(o.img), b]) : b);
    }
  }
  app.appendChild(box);
  // la mano e gli Intrighi
  if (mia.mano.length && !(att && att.uid === uid && att.carte && att.carte.length)) {
    app.appendChild(el('h2', { testo: 'La tua mano' }));
    const f = el('div', { classe: 'carte' });
    mia.mano.forEach((c) => f.appendChild(immagine(c.img)));
    app.appendChild(f);
  }
  if (mia.intrighi.length) {
    app.appendChild(el('h2', { testo: 'I tuoi Intrighi' }));
    const f = el('div', { classe: 'carte' });
    mia.intrighi.forEach((c) => f.appendChild(immagine(c.img)));
    app.appendChild(f);
  }
  app.appendChild(el('div', { classe: 'piccolo', testo: `Mazzo ${mia.mazzo} - Scarti ${mia.scarti}` }));
  app.appendChild(el('button', { classe: 'chiaro', testo: 'Il mio Leader', tocca: () => { grande = mia.leader_img; disegna(); } }));
  // gli altri e il diario
  app.appendChild(el('h2', { testo: 'Giocatori' }));
  d.G.forEach((g) => app.appendChild(el('div', { classe: 'piccolo', testo: `${g.nome}: ${g.pv} PV, forza ${g.forza}, truppe nel Conflitto ${g.conf}` })));
  app.appendChild(el('h2', { testo: 'Diario' }));
  (d.log || []).forEach((t) => app.appendChild(el('div', { classe: 'piccolo', testo: t })));
}

disegna();
if (codice.length === 4 && nome) entra();
