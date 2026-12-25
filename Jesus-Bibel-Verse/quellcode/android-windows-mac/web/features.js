/* Jesus – Bibel & Verse · Android & Windows · Kalender, Wachsen, Quiz, Spiele, Wallpaper, Belohnungen */
'use strict';

// ---------- Senfkörner, Serie, Zähler ----------
const Game = window.Game = {
  d: store.get('game', { xp: 0, last: '', streak: 0, best: 0, counts: {}, once: {}, done: {} }),
  // v3.5: Senfkörner gehören zum Rang. Seit den 40 Rängen konnte der Rang höher sein als die gezählten Senfkörner – der Balken bewegte sich dann nie.
  least() { const r = RANKS()[this.level() - 1]; return r ? r.xp : 0; },
  lift() { if (RANKS().length > 1 && this.d.xp < this.least()) { this.d.xp = this.least(); this.save(); } },
  num(n = this.d.xp) { return n.toLocaleString(EN_MODE ? 'en' : 'de'); },
  today(d = new Date()) { return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); },
  save() { store.set('game', this.d); },
  // v2.8: aus 20 Rängen wurden 40 – der erreichte Rang bleibt gleich, nur die Nummer ändert sich
  migrate() { if (this.d.r40) return; const m = Math.max(this.d.maxLvl || 1, [0, 80, 180, 320, 500, 720, 980, 1280, 1620, 2000, 2500, 3100, 3800, 4600, 5500, 6600, 7900, 9400, 11200, 13500].filter(x => this.d.xp >= x).length); this.d.maxLvl = m >= 20 ? 40 : 2 * m - 1; this.d.r40 = 1; this.save(); },
  // v3.4: Vom 39. zum 40. Rang führt der Abschlusstest. Wer schon Prophet war, bleibt es.
  migrateFinal() { if (this.d.fin34) return; this.d.fin34 = 1; if ((this.d.maxLvl || 1) >= 40) this.d.final = 1; this.save(); },
  FINAL: { n: 15, pass: 12, wait: 10 * 60000 },
  finalReady() { return !this.d.final && Math.max(this.d.maxLvl || 1, ...RANKS().filter(r => this.d.xp >= r.xp).map(r => r.l)) >= 40; },
  touch() {
    const t = this.today(), y = this.today(new Date(Date.now() - 864e5));
    if (this.d.last === t) return;
    this.d.streak = this.d.last === y ? this.d.streak + 1 : 1;
    this.d.best = Math.max(this.d.best || 0, this.d.streak);
    this.d.last = t;
  },
  count(counter, onceKey) {
    if (onceKey && this.d.once[onceKey]) return;
    if (onceKey) this.d.once[onceKey] = 1;
    this.d.counts[counter] = (this.d.counts[counter] || 0) + 1; this.save();
  },
  // Höchstens so viele Senfkörner am Tag; allein die drei Tagesaufgaben bringen 200
  DAY_LIMIT: 2500,
  todaySeeds() { return this.d.day && this.d.day.d === this.today() ? this.d.day.n : 0; },
  // v3.1: Höchstens 10 Gebete am Tag zählen – beten und lesen geht weiter, nur ohne Senfkörner
  PRAYER_LIMIT: 10,
  prayersToday() { const t = '.' + this.today(); return Object.keys(this.d.once).filter(k => k.startsWith('pray.') && k.endsWith(t)).length; },
  prayersFull() { return this.prayersToday() >= this.PRAYER_LIMIT; },
  prayerNote() { return this.prayersFull() ? (EN_MODE ? `Today ${this.PRAYER_LIMIT} of ${this.PRAYER_LIMIT} prayers – seeds are back tomorrow` : `Heute ${this.PRAYER_LIMIT} von ${this.PRAYER_LIMIT} Gebeten – Senfkörner gibt es morgen wieder`) : (EN_MODE ? `Today ${this.prayersToday()} of ${this.PRAYER_LIMIT} prayers` : `Heute ${this.prayersToday()} von ${this.PRAYER_LIMIT} Gebeten`); },
  award(want, onceKey, counter, quiet) {
    if (onceKey && this.d.once[onceKey]) return false;
    if (onceKey && onceKey.startsWith('pray.') && this.prayersFull()) { toast(this.prayerNote()); return false; }
    if (onceKey) this.d.once[onceKey] = 1;
    const before = this.level(), least = this.least(), had = this.todaySeeds(), n = want > 0 ? Math.min(want, Math.max(0, this.DAY_LIMIT - had)) : want;
    if (n > 0) this.d.day = { d: this.today(), n: had + n };
    this.d.xp = Math.max(least, this.d.xp + n); if (counter) this.d.counts[counter] = (this.d.counts[counter] || 0) + 1;
    this.touch(); this.save();
    const after = this.level();
    if (!quiet || after > before) toast(after > before ? `🎉 Neuer Rang: ${RANKS()[after - 1].n}!` : n === 0 && want > 0 ? (EN_MODE ? `Today: ${had} mustard seeds` : `Heute: ${had} Senfkörner`) : `${n > 0 ? '+' : ''}${n} ${EN_MODE ? (n === 1 ? 'mustard seed' : 'mustard seeds') : n === 1 ? 'Senfkorn' : 'Senfkörner'}`);
    return true;
  },
  level() { let l = 1; for (const r of RANKS()) if (this.d.xp >= r.xp) l = r.l; if (l > (this.d.maxLvl || 1)) { this.d.maxLvl = l; } l = Math.max(l, this.d.maxLvl || 1); return l >= 40 && !this.d.final ? 39 : l; },
  streakNow() { const t = this.today(), y = this.today(new Date(Date.now() - 864e5)); return (this.d.last === t || this.d.last === y) ? this.d.streak : 0; },
  c(k) { return this.d.counts[k] || 0; },
  // Spiele: 1–2 Senfkörner je gewonnenem Spiel (je nach Schwierigkeit), höchstens 10 am Tag
  win(points = 1) {
    const t = this.today(), keys = Object.keys(this.d.once).filter(k => k.startsWith('gwin.' + t + '.'));
    const sum = keys.reduce((a, k) => a + (+k.split('.').pop() || 2), 0), pts = Math.min(Math.max(points, 1), 2, 10 - sum);
    if (pts <= 0) { this.count('game'); toast(EN_MODE ? 'Well played! Today\'s 10 game seeds are already yours.' : 'Gut gespielt! Die 10 Spiel-Senfkörner für heute hast du schon.'); return false; }
    return this.award(pts, 'gwin.' + t + '.' + (keys.length + 1) + '.' + pts, 'game');
  },
  // Senfkorn-Garten: 1 Senfkorn je Ernte, eigener Topf mit höchstens 30 am Tag
  garden() {
    const t = this.today(), n = Object.keys(this.d.once).filter(k => k.startsWith('gart.' + t + '.')).length;
    if (n >= 30) { this.count('game'); return false; }
    return this.award(1, 'gart.' + t + '.' + (n + 1), 'game');
  }
};
Game.migrate(); Game.migrateFinal();
let CONTENT = null;
// Antworten mischen: die richtige Antwort steht nicht mehr immer an erster Stelle (fest je Frage, damit Auflösung passt)
function shuffleOptions(q, salt) {
  let x = 7; for (const ch of String(q.id || q.q) + salt) x = (x * 31 + ch.charCodeAt(0)) % 2147483647;
  const rnd = () => (x = (x * 48271) % 2147483647) / 2147483647;
  const idx = q.o.map((_, i) => i);
  for (let i = idx.length - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [idx[i], idx[j]] = [idx[j], idx[i]]; }
  return { ...q, o: idx.map(i => q.o[i]), c: idx.indexOf(q.c) };
}
async function content() {
  if (!CONTENT) {
    const [d, dq] = await Promise.all([load('app_content'), load('daily_quiz').catch(() => null)]);
    const pool = dq ? dq.map(q => ({ id: 'd' + q.id, q: EN_MODE ? q.q_en : q.q, o: EN_MODE ? q.o_en : q.o, c: 0, w: EN_MODE ? q.r_en : q.r })) : d.quiz;
    CONTENT = { ...d, quiz: pool.map(q => shuffleOptions(q, 'q')) }; Game.lift();
  }
  return CONTENT;
}
const RANKS = () => (CONTENT ? CONTENT.ranks : [{ l: 1, n: 'Suchender', xp: 0 }]);
content();

// ---------- Bibelstelle als Fenster ----------
function findPassage(text) {
  if (!text) return null;
  const re = /(?:[1-5]\.?\s?)?[A-Za-zÄÖÜäöüß]{2,}\s+\d+(?:\s*[,:]\s*\d+)?/g; let m;
  while ((m = re.exec(text))) { const r = parseRef(m[0]); if (r) return r; }
  for (const w of text.split(/[\s,;–()-]+/)) if (w.length >= 3) { const r = parseRef(w + ' 1'); if (r) return { b: r.b, c: 1, v: null }; }
  return null;
}
async function showPassage(r0) {
  const books = await bible(S.tr); let ref = { b: r0.b, c: r0.c, v: versePos(S.tr, r0.b, r0.c, r0.v) };
  // Vers steht in unserer Ausgabe am Ende des vorigen Kapitels (z. B. Jona 2,1)
  if (r0.v && !EN_MODE && S.tr !== 'sch' && r0.v - shiftOf(r0.b, r0.c) < 1 && r0.c > 1) ref = { b: r0.b, c: r0.c - 1, v: books[r0.b - 1][r0.c - 2].length + r0.v - shiftOf(r0.b, r0.c) };
  const ch = books[ref.b - 1][ref.c - 1] || [];
  sheet(`<div class="eyebrow">${TRANSLATIONS[S.tr]}</div><h1 style="margin:6px 0 14px">${BOOKS[ref.b - 1]} ${ref.c}</h1>
    <div class="verses">${ch.map((t, i) => `<p id="pv${i + 1}" class="${ref.v === i + 1 ? 'hl' : ''}"><sup>${verseNo(S.tr, ref.b, ref.c, i + 1)}</sup>${esc(cleanBibleText(t))}</p>`).join('')}</div>
    <button class="btn full" style="position:sticky;bottom:0;margin-top:14px" id="readOn">In der Bibel weiterlesen</button>`);
  if (ref.v) setTimeout(() => { const el = $('#pv' + ref.v); if (el) el.scrollIntoView({ block: 'center' }); }, 80);
  $('#readOn').onclick = () => { closeSheet(); go('bibel', { b: ref.b, c: ref.c, v: ref.v }); };
}
function readButton(src) {
  const r = findPassage(src);
  if (!r) return `<div class="source">ℹ️ ${esc(src)}</div>`;
  return `<button class="btn ghost full read-btn" style="justify-content:space-between;margin-top:8px" data-ref='${JSON.stringify(r)}'><span class="gold">📖 ${EN_MODE ? 'Read' : 'Nachlesen'}: ${esc(src)}</span><span class="chev">›</span></button>`;
}
document.addEventListener('click', e => { const b = e.target.closest('.read-btn[data-ref]'); if (b) showPassage(JSON.parse(b.dataset.ref)); });

// ---------- Gedrückt halten zum Bestätigen ----------
function holdButton(id, label, onDone) {
  setTimeout(() => {
    const b = $('#' + id); if (!b) return; let t = null;
    const start = e => { e.preventDefault(); clearTimeout(t); if (b.disabled) return; b.classList.add('holding'); t = setTimeout(() => { b.classList.remove('holding'); if (navigator.vibrate) try { navigator.vibrate(30); } catch {} onDone(); }, 900); };
    const stop = () => { clearTimeout(t); b.classList.remove('holding'); };
    b.addEventListener('keydown', e => { if ((e.key === 'Enter' || e.key === ' ') && !e.repeat) start(e); }); b.addEventListener('keyup', stop); b.addEventListener('contextmenu', e => e.preventDefault());
    b.addEventListener('pointerdown', start); ['pointerup', 'pointerleave', 'pointercancel'].forEach(x => b.addEventListener(x, stop));
  }, 0);
  return `<button class="btn full hold" id="${id}"><span class="fill"></span><span>${label}</span></button>`;
}

// ---------- KALENDER ----------
const LCOL = { white: '#E8E2D0', violet: '#9F86D9', red: '#E07070', green: '#7FC79A', birth: '#8CC8F0', death: '#B8A8F0', event: '#F0A868' };
const HIST_LABEL = { birth: ['Geburtstag', 'Birthday', '🎂'], death: ['Todestag', 'Anniversary of death', '✝'], event: ['Kirchengeschichte', 'Church history', '📜'] };
const SEASON_COL = { 'Advent': '#9F86D9', 'Weihnachtszeit': '#E6BE85', 'Passionszeit': '#9F86D9', 'Osterzeit': '#E6BE85', 'Pfingstzeit': '#E07070', 'Epiphaniaszeit': '#7FC79A', 'Trinitatiszeit': '#7FC79A' };
// Was an einem Tag ist: feste Farbe, festes Zeichen – Todestage mit Kreuz
const MARKS = { fest: 'var(--gold)', gedenk: 'var(--sage)', birth: LCOL.birth, death: LCOL.death, event: LCOL.event };
const markOf = ev => ev.kind === 'history' ? ev.col : ev.kind === 'fest' ? 'fest' : 'gedenk';
const marksOf = evs => Object.keys(MARKS).filter(k => evs.some(e => markOf(e) === k)).slice(0, 3);
const markHtml = (k, cls = '') => `<i class="${cls} ${k === 'death' ? (cls ? 'mk-x' : 'x') : ''}" style="background:${MARKS[k]}"></i>`;
const dayD = (y, m, d) => new Date(y, m - 1, d);
const sameDay = (a, b) => a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
function adv4(y) { const d = dayD(y, 12, 24); return addDays(d, -d.getDay()); }
const calCache = {};
function churchEvents(y) {
  if (calCache[y]) return calCache[y];
  const L = []; const ev = (d, t, info, kind = 'fest', col = 'white') => L.push({ d, t, info, kind, col });
  const e = easter(y), a4 = adv4(y), a1 = addDays(a4, -21);
  ev(addDays(e, -46), 'Aschermittwoch', 'Die Passionszeit beginnt: 40 Tage auf dem Weg zum Kreuz.', 'fest', 'violet');
  ev(addDays(e, -7), 'Palmsonntag', 'Jesus zieht in Jerusalem ein.', 'fest', 'violet');
  ev(addDays(e, -3), 'Gründonnerstag', 'Jesus feiert das letzte Abendmahl mit seinen Jüngern.');
  ev(addDays(e, -2), 'Karfreitag', 'Jesus stirbt am Kreuz.', 'fest', 'violet');
  ev(e, 'Ostersonntag', 'Christus ist auferstanden!');
  ev(addDays(e, 1), 'Ostermontag', 'Die Jünger auf dem Weg nach Emmaus.');
  ev(addDays(e, 39), 'Christi Himmelfahrt', 'Jesus kehrt zum Vater zurück.');
  ev(addDays(e, 49), 'Pfingstsonntag', 'Der Heilige Geist kommt – Geburtstag der Kirche.', 'fest', 'red');
  ev(addDays(e, 50), 'Pfingstmontag', 'Zweiter Tag des Pfingstfestes.', 'fest', 'red');
  ev(addDays(e, 56), 'Trinitatis', 'Fest der Dreieinigkeit: Vater, Sohn und Heiliger Geist.');
  ev(addDays(a1, -11), 'Buß- und Bettag', 'Ein Tag zum Innehalten, Umkehren und Beten.', 'fest', 'violet');
  ev(addDays(a1, -7), 'Ewigkeitssonntag', 'Wir denken an die Verstorbenen und an Gottes neue Welt.');
  [a1, addDays(a1, 7), addDays(a1, 14), a4].forEach((d, i) => ev(d, `${i + 1}. Advent`, 'Eine Kerze mehr: Wir warten auf das Kommen Christi.', 'fest', 'violet'));
  const o1 = dayD(y, 10, 1); ev(addDays(o1, (7 - o1.getDay()) % 7), 'Erntedankfest', 'Danke für Brot, Arbeit und alles, was wächst.', 'fest', 'green');
  ev(dayD(y, 1, 1), 'Neujahr', 'Im Namen Jesu beginnt das neue Jahr.');
  ev(dayD(y, 1, 6), 'Epiphanias', 'Die Weisen aus dem Morgenland finden das Kind.');
  ev(dayD(y, 2, 2), 'Darstellung des Herrn', 'Simeon erkennt in Jesus das Licht für die Völker.');
  ev(dayD(y, 3, 25), 'Ankündigung der Geburt des Herrn', 'Der Engel Gabriel kommt zu Maria.');
  ev(dayD(y, 6, 24), 'Johannistag', 'Geburt Johannes des Täufers.', 'gedenk');
  ev(dayD(y, 9, 29), 'Michaelis', 'Tag des Erzengels Michael und aller Engel.', 'gedenk');
  ev(dayD(y, 10, 31), 'Reformationstag', '1517 veröffentlichte Martin Luther seine 95 Thesen.', 'fest', 'red');
  ev(dayD(y, 11, 11), 'Martinstag', 'Martin teilte seinen Mantel mit einem Bettler.', 'gedenk', 'green');
  ev(dayD(y, 12, 6), 'Nikolaus', 'Gedenktag des Bischofs Nikolaus von Myra, der Armen und Kindern half.', 'gedenk', 'red');
  ev(dayD(y, 12, 13), 'Lucia', 'Gedenktag der Lichtträgerin Lucia.', 'gedenk', 'red');
  ev(dayD(y, 12, 24), 'Heiligabend', 'Christus ist geboren!');
  ev(dayD(y, 12, 25), 'Christfest', '1. Weihnachtstag: Gott wird Mensch.');
  ev(dayD(y, 12, 26), 'Stephanus', '2. Weihnachtstag – Gedenken an den ersten Märtyrer.', 'gedenk', 'red');
  ev(dayD(y, 12, 27), 'Apostel Johannes', 'Gedenktag des Apostels und Evangelisten Johannes.', 'gedenk');
  ev(dayD(y, 12, 28), 'Tag der unschuldigen Kinder', 'Gedenken an die Kinder von Bethlehem.', 'gedenk', 'red');
  ev(dayD(y, 12, 31), 'Altjahrsabend', 'Dank für das vergangene Jahr.');
  ['„O Weisheit“', '„O Adonai“ – Herr', '„O Wurzel Jesse“', '„O Schlüssel Davids“', '„O Morgenstern“', '„O König der Völker“', '„O Immanuel“ – Gott mit uns']
    .forEach((t, i) => ev(dayD(y, 12, 17 + i), t, 'O-Antiphonen: Bis zum 23.12. wird der kommende Christus jeden Abend mit einem alten Namen aus der Bibel angerufen.', 'antiphon', 'violet'));
  // Kirchengeschichte: Geburtstage (b), Todestage (d), Ereignisse (e)
  [[1, 1, 1484, "b", "Huldrych Zwingli wird geboren, Reformator in Zürich", "Huldrych Zwingli, reformer of Zurich, is born"], [1, 1, 1894, "d", "Heinrich Hertz stirbt – Entdecker der elektromagnetischen Wellen", "Heinrich Hertz dies – discoverer of electromagnetic waves"], [1, 5, 1970, "d", "Max Born stirbt – Physiker und Nobelpreisträger", "Max Born dies – physicist and Nobel laureate"], [1, 8, 1642, "d", "Galileo Galilei stirbt – Astronom und Physiker", "Galileo Galilei dies – astronomer and physicist"], [1, 9, 1908, "d", "Wilhelm Busch stirbt – Dichter und Zeichner von „Max und Moritz“", "Wilhelm Busch dies – author and artist of “Max and Moritz”"], [1, 14, 1874, "d", "Philipp Reis stirbt – Erfinder des ersten Telefons", "Philipp Reis dies – inventor of an early telephone"], [1, 14, 1875, "b", "Albert Schweitzer wird geboren, Theologe und Urwaldarzt", "Albert Schweitzer, theologian and jungle doctor, is born"], [1, 15, 1929, "b", "Martin Luther King wird geboren, Pastor und Bürgerrechtler", "Martin Luther King Jr., pastor and civil rights leader, is born"], [1, 21, 1815, "d", "Matthias Claudius stirbt – Dichter von „Der Mond ist aufgegangen“", "Matthias Claudius dies – poet and hymn writer"], [1, 23, 1945, "d", "Helmuth James Graf von Moltke stirbt – Christ und Widerstandskämpfer", "Helmuth James Graf von Moltke dies – Christian and resistance fighter"], [1, 26, 1891, "d", "Nicolaus Otto stirbt – Erfinder des Ottomotors", "Nicolaus Otto dies – inventor of the four-stroke engine"], [1, 27, 2016, "d", "Artur Fischer stirbt – Erfinder des Dübels", "Artur Fischer dies – inventor of the plastic wall plug"], [1, 28, 814, "d", "Karl der Große stirbt – Kaiser, „Vater Europas“", "Charlemagne dies – emperor, “father of Europe”"], [1, 29, 1499, "b", "Katharina von Bora wird geboren, Luthers Ehefrau", "Katharina von Bora, Luther's wife, is born"], [1, 30, 1951, "d", "Ferdinand Porsche stirbt – Autokonstrukteur", "Ferdinand Porsche dies – car designer"], [1, 31, 1888, "d", "Don Bosco stirbt – Priester, Vater der Straßenkinder", "John Bosco dies – priest and friend of street children"], [2, 1, 1976, "d", "Werner Heisenberg stirbt – Physiker, Begründer der Quantenmechanik", "Werner Heisenberg dies – physicist, founder of quantum mechanics"], [2, 3, 1468, "d", "Johannes Gutenberg stirbt – Erfinder des Buchdrucks, druckte die erste Bibel", "Johannes Gutenberg dies – inventor of the printing press, printed the first Bible"], [2, 4, 1906, "b", "Dietrich Bonhoeffer wird geboren", "Dietrich Bonhoeffer is born"], [2, 5, 1705, "d", "Philipp Jakob Spener stirbt – Vater des Pietismus", "Philipp Jakob Spener dies – father of Pietism"], [2, 10, 1923, "d", "Wilhelm Conrad Röntgen stirbt – Entdecker der Röntgenstrahlen", "Wilhelm Conrad Röntgen dies – discoverer of X-rays"], [2, 12, 1804, "d", "Immanuel Kant stirbt – Philosoph aus Königsberg", "Immanuel Kant dies – philosopher from Königsberg"], [2, 13, 1883, "d", "Richard Wagner stirbt – Komponist", "Richard Wagner dies – composer"], [2, 15, 1781, "d", "Gotthold Ephraim Lessing stirbt – Dichter von „Nathan der Weise“", "Gotthold Ephraim Lessing dies – author of “Nathan the Wise”"], [2, 16, 1497, "b", "Philipp Melanchthon wird geboren", "Philip Melanchthon is born"], [2, 17, 1856, "d", "Heinrich Heine stirbt – Dichter", "Heinrich Heine dies – poet"], [2, 18, 1546, "d", "Martin Luther stirbt in Eisleben", "Martin Luther dies in Eisleben"], [2, 21, 2018, "d", "Billy Graham stirbt – Evangelist", "Billy Graham dies – evangelist"], [2, 22, 1943, "d", "Sophie und Hans Scholl sterben – Widerstandsgruppe „Weiße Rose“, hingerichtet", "Sophie and Hans Scholl die – “White Rose” resistance, executed"], [2, 23, 1685, "b", "Georg Friedrich Händel wird geboren, Komponist des „Messias“", "George Frideric Handel, composer of \"Messiah\", is born"], [2, 23, 1719, "d", "Bartholomäus Ziegenbalg stirbt – erster evangelischer Missionar in Indien", "Bartholomäus Ziegenbalg dies – first Protestant missionary to India"], [2, 23, 1855, "d", "Carl Friedrich Gauß stirbt – Mathematiker", "Carl Friedrich Gauss dies – mathematician"], [3, 2, 1791, "d", "John Wesley stirbt, Gründer der Methodisten", "John Wesley, founder of Methodism, dies"], [3, 6, 1900, "d", "Gottlieb Daimler stirbt – Pionier des Automobils", "Gottlieb Daimler dies – automobile pioneer"], [3, 6, 1984, "d", "Martin Niemöller stirbt – Pfarrer der Bekennenden Kirche", "Martin Niemöller dies – pastor of the Confessing Church"], [3, 7, 1274, "d", "Thomas von Aquin stirbt, großer Lehrer der Kirche", "Thomas Aquinas, great teacher of the church, dies"], [3, 8, 1917, "d", "Ferdinand Graf von Zeppelin stirbt – Erbauer der Zeppelin-Luftschiffe", "Ferdinand Graf von Zeppelin dies – builder of the Zeppelin airships"], [3, 10, 1898, "d", "Georg Müller stirbt – Vater der Waisenkinder in Bristol", "George Müller dies – cared for thousands of orphans in Bristol"], [3, 12, 1607, "b", "Paul Gerhardt wird geboren, Dichter von „Befiehl du deine Wege“", "Paul Gerhardt, hymn writer, is born"], [3, 12, 1942, "d", "Robert Bosch stirbt – Erfinder und Unternehmer", "Robert Bosch dies – inventor and entrepreneur"], [3, 14, 1803, "d", "Friedrich Gottlieb Klopstock stirbt – Dichter von „Der Messias“", "Friedrich Gottlieb Klopstock dies – poet of “The Messiah”"], [3, 17, 461, "d", "Patrick von Irland stirbt – brachte den Iren das Evangelium", "Patrick of Ireland dies – brought the gospel to Ireland"], [3, 21, 1487, "d", "Niklaus von Flüe stirbt – Einsiedler und Friedensstifter", "Nicholas of Flüe dies – hermit and peacemaker"], [3, 21, 1685, "b", "Johann Sebastian Bach wird geboren", "Johann Sebastian Bach is born"], [3, 22, 1832, "d", "Johann Wolfgang von Goethe stirbt – Dichter von „Faust“", "Johann Wolfgang von Goethe dies – poet of “Faust”"], [3, 22, 1903, "b", "Jochen Klepper wird geboren, Liederdichter („Die Nacht ist vorgedrungen“)", "Jochen Klepper, German hymn writer, is born"], [3, 26, 1827, "d", "Ludwig van Beethoven stirbt – Komponist", "Ludwig van Beethoven dies – composer"], [3, 31, 1917, "d", "Emil von Behring stirbt – Arzt, besiegte die Diphtherie", "Emil von Behring dies – physician who defeated diphtheria"], [4, 2, 1910, "d", "Friedrich von Bodelschwingh stirbt – Pastor, Vater der Anstalten in Bethel", "Friedrich von Bodelschwingh dies – pastor, founder of the Bethel homes"], [4, 2, 2005, "d", "Papst Johannes Paul II. stirbt – Papst aus Polen", "Pope John Paul II dies – pope from Poland"], [4, 3, 1769, "d", "Gerhard Tersteegen stirbt – Liederdichter („Gott ist gegenwärtig“)", "Gerhard Tersteegen dies – hymn writer"], [4, 3, 1897, "d", "Johannes Brahms stirbt – Komponist („Ein deutsches Requiem“)", "Johannes Brahms dies – composer (“A German Requiem”)"], [4, 4, 1929, "d", "Carl Benz stirbt – Erfinder des Automobils", "Carl Benz dies – inventor of the automobile"], [4, 4, 1968, "d", "Martin Luther King wird ermordet", "Martin Luther King Jr. is assassinated"], [4, 6, 1528, "d", "Albrecht Dürer stirbt – Maler der „Betenden Hände“", "Albrecht Dürer dies – painter of the “Praying Hands”"], [4, 7, 1881, "d", "Johann Hinrich Wichern stirbt, Erfinder des Adventskranzes", "Johann Hinrich Wichern, inventor of the Advent wreath, dies"], [4, 8, 1835, "d", "Wilhelm von Humboldt stirbt – Gelehrter und Bildungsreformer", "Wilhelm von Humboldt dies – scholar and education reformer"], [4, 9, 1945, "d", "Dietrich Bonhoeffer wird hingerichtet", "Dietrich Bonhoeffer is executed"], [4, 14, 1759, "d", "Georg Friedrich Händel stirbt", "George Frideric Handel dies"], [4, 14, 1935, "d", "Emmy Noether stirbt – Mathematikerin", "Emmy Noether dies – mathematician"], [4, 15, 1892, "b", "Corrie ten Boom wird geboren, rettete Juden im Zweiten Weltkrieg", "Corrie ten Boom, who hid Jews in World War II, is born"], [4, 15, 1983, "d", "Corrie ten Boom stirbt – rettete Juden im Zweiten Weltkrieg", "Corrie ten Boom dies – hid Jews in World War II"], [4, 18, 1521, "e", "Luther vor dem Reichstag in Worms: „Hier stehe ich“", "Luther before the Diet of Worms: \"Here I stand\""], [4, 18, 1873, "d", "Justus von Liebig stirbt – Chemiker, Vater des Düngers", "Justus von Liebig dies – chemist, father of fertilizer"], [4, 18, 1955, "d", "Albert Einstein stirbt – Physiker, Relativitätstheorie", "Albert Einstein dies – physicist, theory of relativity"], [4, 19, 1560, "d", "Philipp Melanchthon stirbt", "Philip Melanchthon dies"], [4, 19, 1967, "d", "Konrad Adenauer stirbt – erster deutscher Bundeskanzler", "Konrad Adenauer dies – first chancellor of West Germany"], [4, 21, 1109, "d", "Anselm von Canterbury stirbt – Theologe", "Anselm of Canterbury dies – theologian"], [4, 21, 1808, "b", "Johann Hinrich Wichern wird geboren, Gründer der Inneren Mission", "Johann Hinrich Wichern, founder of the Inner Mission, is born"], [4, 22, 1945, "d", "Käthe Kollwitz stirbt – Künstlerin", "Käthe Kollwitz dies – artist"], [5, 3, 1728, "e", "Zinzendorf gibt in Herrnhut die erste Losung aus", "Zinzendorf issues the first Moravian daily watchword in Herrnhut"], [5, 4, 1521, "e", "Luther wird zum Schutz auf die Wartburg gebracht", "Luther is taken to the Wartburg for his protection"], [5, 4, 1938, "d", "Carl von Ossietzky stirbt – Friedensnobelpreisträger", "Carl von Ossietzky dies – Nobel Peace Prize laureate"], [5, 5, 1977, "d", "Ludwig Erhard stirbt – Kanzler, Vater des „Wirtschaftswunders“", "Ludwig Erhard dies – chancellor, father of the “economic miracle”"], [5, 6, 1859, "d", "Alexander von Humboldt stirbt – Naturforscher und Entdecker", "Alexander von Humboldt dies – naturalist and explorer"], [5, 7, 1840, "d", "Caspar David Friedrich stirbt – Maler der Romantik", "Caspar David Friedrich dies – Romantic painter"], [5, 9, 1760, "d", "Nikolaus Ludwig von Zinzendorf stirbt", "Nicolaus Ludwig von Zinzendorf dies"], [5, 9, 1805, "d", "Friedrich Schiller stirbt – Dichter der „Ode an die Freude“", "Friedrich Schiller dies – poet of the “Ode to Joy”"], [5, 9, 1909, "d", "Margarete Steiff stirbt – Unternehmerin, Mutter des Teddybären", "Margarete Steiff dies – entrepreneur, mother of the teddy bear"], [5, 20, 325, "e", "Das Konzil von Nicäa beginnt", "The Council of Nicaea opens"], [5, 20, 1896, "d", "Clara Schumann stirbt – Pianistin und Komponistin", "Clara Schumann dies – pianist and composer"], [5, 21, 1686, "d", "Otto von Guericke stirbt – Erfinder der Vakuumpumpe", "Otto von Guericke dies – inventor of the vacuum pump"], [5, 24, 1543, "d", "Nikolaus Kopernikus stirbt – Astronom: Die Erde kreist um die Sonne", "Nicolaus Copernicus dies – astronomer: the earth orbits the sun"], [5, 24, 1738, "e", "John Wesley spürt sein Herz „seltsam erwärmt“", "John Wesley feels his heart \"strangely warmed\""], [5, 26, 1700, "b", "Nikolaus Ludwig von Zinzendorf wird geboren", "Nicolaus Ludwig von Zinzendorf is born"], [5, 27, 1564, "d", "Johannes Calvin stirbt in Genf", "John Calvin dies in Geneva"], [5, 27, 1676, "d", "Paul Gerhardt stirbt", "Paul Gerhardt dies"], [5, 27, 1910, "d", "Robert Koch stirbt – Arzt, Entdecker des Tuberkulose-Erregers", "Robert Koch dies – physician who discovered the tuberculosis bacterium"], [5, 30, 1431, "d", "Jeanne d’Arc stirbt – Glaubensheldin aus Frankreich", "Joan of Arc dies – French heroine of faith"], [5, 31, 1680, "d", "Joachim Neander stirbt – Dichter von „Lobe den Herren“", "Joachim Neander dies – author of “Praise to the Lord, the Almighty”"], [5, 31, 1934, "e", "Die Barmer Theologische Erklärung wird beschlossen", "The Barmen Theological Declaration is adopted"], [6, 3, 1905, "d", "Hudson Taylor stirbt – Missionar in China", "Hudson Taylor dies – missionary to China"], [6, 5, 754, "d", "Bonifatius stirbt – Apostel der Deutschen", "Boniface dies – apostle of the Germans"], [6, 7, 1826, "d", "Joseph von Fraunhofer stirbt – Physiker und Optiker", "Joseph von Fraunhofer dies – physicist and optician"], [6, 8, 1727, "d", "August Hermann Francke stirbt – Gründer der Franckeschen Stiftungen in Halle", "August Hermann Francke dies – founder of the Francke Foundations in Halle"], [6, 10, 1190, "d", "Friedrich Barbarossa stirbt – Kaiser", "Frederick Barbarossa dies – emperor"], [6, 13, 1525, "e", "Martin Luther heiratet Katharina von Bora", "Martin Luther marries Katharina von Bora"], [6, 16, 1977, "d", "Wernher von Braun stirbt – Raketenbauer der Mondlandung", "Wernher von Braun dies – rocket engineer of the moon landing"], [6, 16, 2017, "d", "Helmut Kohl stirbt – Kanzler der deutschen Einheit", "Helmut Kohl dies – chancellor of German reunification"], [6, 21, 1852, "d", "Friedrich Fröbel stirbt – Erfinder des Kindergartens", "Friedrich Fröbel dies – inventor of the kindergarten"], [6, 25, 1530, "e", "Das Augsburger Bekenntnis wird verlesen", "The Augsburg Confession is presented"], [6, 28, 1703, "b", "John Wesley wird geboren", "John Wesley is born"], [6, 29, 1950, "d", "Melitta Bentz stirbt – Erfinderin des Kaffeefilters", "Melitta Bentz dies – inventor of the coffee filter"], [7, 6, 1415, "d", "Jan Hus wird in Konstanz verbrannt", "Jan Hus is burned at Constance"], [7, 6, 1854, "d", "Georg Simon Ohm stirbt – Physiker, Ohmsches Gesetz", "Georg Simon Ohm dies – physicist, Ohm’s law"], [7, 10, 1509, "b", "Johannes Calvin wird geboren", "John Calvin is born"], [7, 16, 1985, "d", "Heinrich Böll stirbt – Schriftsteller und Nobelpreisträger", "Heinrich Böll dies – writer and Nobel laureate"], [7, 18, 1939, "d", "Paul Schneider stirbt – „Prediger von Buchenwald“", "Paul Schneider dies – “preacher of Buchenwald”"], [7, 19, 1810, "d", "Königin Luise stirbt – Königin von Preußen", "Queen Louise of Prussia dies – queen of Prussia"], [7, 20, 1866, "d", "Bernhard Riemann stirbt – Mathematiker", "Bernhard Riemann dies – mathematician"], [7, 21, 1944, "d", "Claus Schenk Graf von Stauffenberg stirbt – Widerstandskämpfer, hingerichtet", "Claus Schenk Graf von Stauffenberg dies – resistance fighter, executed"], [7, 28, 1750, "d", "Johann Sebastian Bach stirbt", "Johann Sebastian Bach dies"], [7, 28, 1968, "d", "Otto Hahn stirbt – Entdecker der Kernspaltung", "Otto Hahn dies – discoverer of nuclear fission"], [7, 29, 1856, "d", "Robert Schumann stirbt – Komponist", "Robert Schumann dies – composer"], [7, 29, 1974, "d", "Erich Kästner stirbt – Autor von „Emil und die Detektive“", "Erich Kästner dies – author of “Emil and the Detectives”"], [7, 30, 1898, "d", "Otto von Bismarck stirbt – erster Reichskanzler", "Otto von Bismarck dies – first German chancellor"], [7, 31, 1556, "d", "Ignatius von Loyola stirbt – Gründer der Jesuiten", "Ignatius of Loyola dies – founder of the Jesuits"], [8, 9, 1942, "d", "Edith Stein stirbt – Philosophin und Ordensfrau, in Auschwitz ermordet", "Edith Stein dies – philosopher and nun, murdered at Auschwitz"], [8, 9, 1962, "d", "Hermann Hesse stirbt – Schriftsteller und Nobelpreisträger", "Hermann Hesse dies – writer and Nobel laureate"], [8, 10, 1896, "d", "Otto Lilienthal stirbt – erster Mensch, der sicher segelflog", "Otto Lilienthal dies – first person to make repeated glider flights"], [8, 11, 1253, "d", "Klara von Assisi stirbt – Gründerin der Klarissen", "Clare of Assisi dies – founder of the Poor Clares"], [8, 12, 1955, "d", "Thomas Mann stirbt – Schriftsteller und Nobelpreisträger", "Thomas Mann dies – writer and Nobel laureate"], [8, 13, 1727, "e", "Erweckung der Herrnhuter Brüdergemeine beim Abendmahl", "Revival of the Moravian Church at a communion service"], [8, 14, 1941, "d", "Maximilian Kolbe stirbt – gab in Auschwitz sein Leben für einen Familienvater", "Maximilian Kolbe dies – gave his life for a father at Auschwitz"], [8, 15, 1740, "b", "Matthias Claudius wird geboren („Der Mond ist aufgegangen“)", "Matthias Claudius, German poet and hymn writer, is born"], [8, 17, 1786, "d", "Friedrich der Große stirbt – König von Preußen", "Frederick the Great dies – king of Prussia"], [8, 19, 1662, "d", "Blaise Pascal stirbt – Mathematiker und Christ", "Blaise Pascal dies – mathematician and Christian thinker"], [8, 20, 1153, "d", "Bernhard von Clairvaux stirbt – Mönch und Prediger", "Bernard of Clairvaux dies – monk and preacher"], [8, 22, 2011, "d", "Loriot stirbt – Humorist", "Loriot dies – humorist"], [8, 26, 1910, "b", "Mutter Teresa wird geboren", "Mother Teresa is born"], [8, 28, 430, "d", "Augustinus stirbt, Kirchenvater", "Augustine of Hippo, Church Father, dies"], [8, 28, 1995, "d", "Michael Ende stirbt – Autor von „Die unendliche Geschichte“", "Michael Ende dies – author of “The Neverending Story”"], [9, 4, 1965, "d", "Albert Schweitzer stirbt in Lambaréné", "Albert Schweitzer dies in Lambaréné"], [9, 5, 1997, "d", "Mutter Teresa stirbt in Kalkutta", "Mother Teresa dies in Calcutta"], [9, 8, 1894, "d", "Hermann von Helmholtz stirbt – Arzt und Physiker", "Hermann von Helmholtz dies – physician and physicist"], [9, 17, 1179, "d", "Hildegard von Bingen stirbt", "Hildegard of Bingen dies"], [9, 20, 1863, "d", "Jacob Grimm stirbt – Sammler der Grimmschen Märchen", "Jacob Grimm dies – collector of Grimm’s fairy tales"], [9, 20, 1898, "d", "Theodor Fontane stirbt – Schriftsteller („Effi Briest“)", "Theodor Fontane dies – writer (“Effi Briest”)"], [9, 21, 1522, "e", "Luthers deutsches Neues Testament erscheint („Septembertestament“)", "Luther's German New Testament appears (\"September Testament\")"], [9, 25, 1555, "e", "Augsburger Religionsfrieden", "The Peace of Augsburg"], [9, 26, 1902, "d", "Levi Strauss stirbt – Erfinder der Jeans aus Buttenheim", "Levi Strauss dies – inventor of jeans, born in Bavaria"], [9, 29, 1913, "d", "Rudolf Diesel stirbt – Erfinder des Dieselmotors", "Rudolf Diesel dies – inventor of the diesel engine"], [9, 30, 420, "d", "Hieronymus stirbt – übersetzte die Bibel ins Lateinische", "Jerome dies – translated the Bible into Latin"], [10, 3, 1226, "d", "Franz von Assisi stirbt", "Francis of Assisi dies"], [10, 4, 1864, "d", "Theodor Fliedner stirbt – Gründer der Diakonie in Kaiserswerth", "Theodor Fliedner dies – founder of the Kaiserswerth deaconesses"], [10, 4, 1947, "d", "Max Planck stirbt – Physiker, Begründer der Quantentheorie", "Max Planck dies – physicist, founder of quantum theory"], [10, 6, 1536, "d", "William Tyndale stirbt, Übersetzer der englischen Bibel", "William Tyndale, translator of the English Bible, dies"], [10, 8, 1992, "d", "Willy Brandt stirbt – Kanzler und Friedensnobelpreisträger", "Willy Brandt dies – chancellor and Nobel Peace laureate"], [10, 11, 1531, "d", "Huldrych Zwingli fällt bei Kappel", "Huldrych Zwingli dies at Kappel"], [10, 16, 1553, "d", "Lucas Cranach der Ältere stirbt – Maler der Reformation", "Lucas Cranach the Elder dies – painter of the Reformation"], [10, 27, 1968, "d", "Lise Meitner stirbt – Physikerin der Kernspaltung", "Lise Meitner dies – physicist of nuclear fission"], [10, 30, 1910, "d", "Henry Dunant stirbt – Gründer des Roten Kreuzes", "Henry Dunant dies – founder of the Red Cross"], [11, 4, 1847, "d", "Felix Mendelssohn Bartholdy stirbt – Komponist des „Elias“", "Felix Mendelssohn Bartholdy dies – composer of “Elijah”"], [11, 10, 1483, "b", "Martin Luther wird in Eisleben geboren", "Martin Luther is born in Eisleben"], [11, 10, 2015, "d", "Helmut Schmidt stirbt – Bundeskanzler", "Helmut Schmidt dies – German chancellor"], [11, 13, 354, "b", "Augustinus wird geboren", "Augustine of Hippo is born"], [11, 14, 1716, "d", "Gottfried Wilhelm Leibniz stirbt – Universalgelehrter, Vater des Binärcodes", "Gottfried Wilhelm Leibniz dies – polymath, father of the binary code"], [11, 14, 1831, "d", "Georg Wilhelm Friedrich Hegel stirbt – Philosoph", "Georg Wilhelm Friedrich Hegel dies – philosopher"], [11, 15, 1280, "d", "Albertus Magnus stirbt – Gelehrter und Bischof", "Albertus Magnus dies – scholar and bishop"], [11, 15, 1630, "d", "Johannes Kepler stirbt – Astronom, Gesetze der Planetenbahnen", "Johannes Kepler dies – astronomer, laws of planetary motion"], [11, 17, 1231, "d", "Elisabeth von Thüringen stirbt, Helferin der Armen", "Elisabeth of Hungary, helper of the poor, dies"], [11, 22, 1963, "d", "C. S. Lewis stirbt, Autor von „Narnia“", "C. S. Lewis, author of Narnia, dies"], [11, 24, 1572, "d", "John Knox stirbt – Reformator Schottlands", "John Knox dies – reformer of Scotland"], [11, 29, 1898, "b", "C. S. Lewis wird geboren", "C. S. Lewis is born"], [12, 3, 1888, "d", "Carl Zeiss stirbt – Optiker und Unternehmer aus Jena", "Carl Zeiss dies – optician and entrepreneur from Jena"], [12, 4, 1865, "d", "Adolph Kolping stirbt – Priester, Vater der Gesellen", "Adolph Kolping dies – priest, father of the journeymen"], [12, 5, 1791, "d", "Wolfgang Amadeus Mozart stirbt – Komponist", "Wolfgang Amadeus Mozart dies – composer"], [12, 6, 1892, "d", "Werner von Siemens stirbt – Erfinder und Unternehmer", "Werner von Siemens dies – inventor and entrepreneur"], [12, 10, 1851, "d", "Karl Drais stirbt – Erfinder des Laufrads, Vorläufer des Fahrrads", "Karl Drais dies – inventor of the forerunner of the bicycle"], [12, 10, 1968, "d", "Karl Barth stirbt – Theologe", "Karl Barth dies – theologian"], [12, 11, 1942, "d", "Jochen Klepper stirbt", "Jochen Klepper dies"], [12, 12, 1963, "d", "Theodor Heuss stirbt – erster Bundespräsident", "Theodor Heuss dies – first president of West Germany"], [12, 16, 1859, "d", "Wilhelm Grimm stirbt – Sammler der Grimmschen Märchen", "Wilhelm Grimm dies – collector of Grimm’s fairy tales"], [12, 18, 1803, "d", "Johann Gottfried Herder stirbt – Dichter und Theologe", "Johann Gottfried Herder dies – poet and theologian"], [12, 18, 1995, "d", "Konrad Zuse stirbt – Erfinder des ersten Computers", "Konrad Zuse dies – inventor of the first working computer"], [12, 20, 1552, "d", "Katharina von Bora stirbt in Torgau", "Katharina von Bora dies in Torgau"], [12, 26, 1890, "d", "Heinrich Schliemann stirbt – Entdecker von Troja", "Heinrich Schliemann dies – discoverer of Troy"], [12, 29, 1926, "d", "Rainer Maria Rilke stirbt – Dichter", "Rainer Maria Rilke dies – poet"], [12, 29, 1929, "d", "Wilhelm Maybach stirbt – Autokonstrukteur", "Wilhelm Maybach dies – car designer"], [12, 31, 1384, "d", "John Wyclif stirbt – übersetzte die Bibel ins Englische", "John Wycliffe dies – translated the Bible into English"], [12, 31, 2022, "d", "Papst Benedikt XVI. stirbt – Joseph Ratzinger, Papst aus Bayern", "Pope Benedict XVI dies – Joseph Ratzinger, pope from Bavaria"]]
    .forEach(([m, d, yr, k, de, en]) => { const n = y - yr; ev(dayD(y, m, d), EN_MODE ? en : de, EN_MODE ? `${n} years ago today (${yr}).` : `Heute vor ${n} Jahren (${yr}).`, 'history', { b: 'birth', d: 'death', e: 'event' }[k]); });
  return (calCache[y] = L.sort((a, b) => a.d - b.d));
}
const RANK_KIND = { fest: 0, antiphon: 1, gedenk: 2, history: 3 };
const eventsOn = d => churchEvents(d.getFullYear()).filter(x => sameDay(x.d, d)).sort((a, b) => RANK_KIND[a.kind] - RANK_KIND[b.kind]);
function eventDetail(ev) {
  const all = CONTENT ? CONTENT.calendarDetails : {};
  if (ev.kind === 'antiphon') return all.antiphon; if (/\. Advent$/.test(ev.t)) return all.Advent; return all[ev.t];
}
function season(d) {
  const y = d.getFullYear(), t = new Date(y, d.getMonth(), d.getDate()), e = easter(y), a1 = addDays(adv4(y), -21);
  const ash = addDays(e, -46), pent = addDays(e, 49), trin = addDays(e, 56);
  if (t >= dayD(y, 12, 24) || t <= dayD(y, 1, 6)) return ['Weihnachtszeit', 'Gott ist Mensch geworden.'];
  if (t >= a1) return ['Advent', 'Zeit der Erwartung.'];
  if (t >= ash && t < e) return ['Passionszeit', 'Auf dem Weg zum Kreuz.'];
  if (t >= e && t < pent) return ['Osterzeit', 'Christus lebt.'];
  if (t >= pent && t < trin) return ['Pfingstzeit', 'Gottes Geist bewegt.'];
  if (t < ash) return ['Epiphaniaszeit', 'Christus, das Licht für alle.'];
  return ['Trinitatiszeit', 'Zeit zum Wachsen im Glauben.'];
}
let calState = { y: new Date().getFullYear(), m: new Date().getMonth(), sel: new Date() };
// Quiz: erst antippen (auswählen), dann mit „Bestätigen“ aufdecken
function pickConfirm(els, run, anchor) {
  const list = [...els]; let sel = null, ok = null;
  list.forEach(b => b.onclick = () => {
    sel = b; list.forEach(x => x.classList.toggle('sel', x === b));
    if (ok) return;
    ok = document.createElement('button'); ok.className = 'btn full confirm'; ok.style.marginTop = '12px'; ok.textContent = EN_MODE ? 'Confirm' : 'Bestätigen';
    ok.onclick = () => { ok.remove(); list.forEach(x => x.classList.remove('sel')); run(sel); };
    (anchor || list[list.length - 1]).after(ok); ok.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
  });
}
// Kalender-Abo: Feste und Gedenktage im eigenen Kalender (Datei liegt im öffentlichen Projekt)
const CAL_ICS = () => `raw.githubusercontent.com/Bddha0/jesus-bibel-verse/main/Jesus-Bibel-Verse/bibelkalender-${EN_MODE ? 'en' : 'de'}.ics`;
function calSubscribe() {
  const u = CAL_ICS(), name = encodeURIComponent(EN_MODE ? 'Bible calendar' : 'Bibelkalender');
  const links = [['Apple (iPhone, Mac)', 'webcal://' + u], ['Google (Android)', 'https://calendar.google.com/calendar/render?cid=' + encodeURIComponent('webcal://' + u)], ['Outlook (Windows)', `https://outlook.live.com/calendar/0/addfromweb?url=${encodeURIComponent('https://' + u)}&name=${name}`]];
  sheet(`<h1 style="margin-top:0">📅 ${EN_MODE ? 'Add to my calendar' : 'In meinen Kalender'}</h1><p>${EN_MODE ? 'Subscribe once and the feasts and memorial days appear in your own calendar. Which calendar do you use?' : 'Einmal abonnieren, dann stehen Feste und Gedenktage in deinem eigenen Kalender. Welchen Kalender nutzt du?'}</p>${links.map((l, i) => `<button class="btn full" style="margin-top:10px" data-cal="${i}">${l[0]}</button>`).join('')}`);
  document.querySelectorAll('[data-cal]').forEach(b => b.onclick = () => { const url = links[+b.dataset.cal][1]; if (DESK) DESK.open(url); else window.open(url, '_system'); closeSheet(); });
}
PAGES.kalender = async () => {
  await content();
  const { y, m, sel } = calState, today = new Date();
  const first = new Date(y, m, 1), lead = (first.getDay() + 6) % 7, days = new Date(y, m + 1, 0).getDate();
  const title = first.toLocaleDateString(LOCALE(), { month: 'long', year: 'numeric' });
  const [sn, si] = season(sel);
  let cells = (EN_MODE ? ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'] : ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So']).map((l, i) => `<div class="cal-head ${i === 6 ? 'sun' : ''}">${l}</div>`).join('');
  // Kalenderwochen links (ISO, Montag bis Sonntag)
  const nowKw = WDG.week(today), kwCell = d => { const k = WDG.week(d), on = k === nowKw && Math.abs(d - today) < 8 * 864e5; return `<div class="cal-kw ${on ? 'on' : ''}" title="${WDG.kw(d, EN_MODE)}">${k}</div>`; };
  cells = `<div class="cal-kw">${EN_MODE ? 'Wk' : 'KW'}</div>` + cells + kwCell(first) + '<div></div>'.repeat(lead);
  for (let d = 1; d <= days; d++) {
    const date = new Date(y, m, d), ev = eventsOn(date), isT = sameDay(date, today), isS = sameDay(date, sel);
    if (d > 1 && date.getDay() === 1) cells += kwCell(date);
    cells += `<button class="cal-day ${isT ? 'today' : ''} ${isS ? 'sel' : ''} ${date.getDay() === 0 ? 'sun' : ''}" data-d="${d}">
      <span>${d}</span>${ev.length ? `<div class="mk">${marksOf(ev).map(k => markHtml(k)).join('')}</div>` : ''}</button>`;
  }
  const selEv = eventsOn(sel);
  const upcoming = [...churchEvents(today.getFullYear()), ...churchEvents(today.getFullYear() + 1)].filter(x => x.d > today && x.kind !== 'antiphon').slice(0, 5);
  $('#main').innerHTML = `<div class="page">
    <h1>Kalender</h1>
    <div class="row" style="gap:8px;margin-bottom:14px"><span class="chip on" style="background:${SEASON_COL[sn]};color:#1A1A1A">${sn}</span><span class="muted" style="font-size:.88em">${si}</span></div>
    <div class="card cal">
      <div class="row" style="justify-content:space-between;margin-bottom:12px">
        <button class="btn small ghost" id="prevM">‹</button><b style="font-family:var(--serif);font-size:1.15em">${title}</b><button class="btn small ghost" id="nextM">›</button></div>
      <div class="cal-grid">${cells}</div>
      <div class="row" style="justify-content:center;gap:16px;margin-top:12px;font-size:.75em" class="muted">
        <span class="row" style="gap:5px"><i class="lg" style="border:2px solid var(--lav)"></i>Heute</span><span class="row" style="gap:5px"><i class="lg" style="background:var(--gold)"></i>Fest</span><span class="row" style="gap:5px"><i class="lg" style="background:var(--sage)"></i>Gedenktag</span></div>
      <div class="row" style="justify-content:center;gap:16px;margin-top:6px;font-size:.75em;flex-wrap:wrap">${Object.entries(HIST_LABEL).map(([k, l]) => `<span class="row" style="gap:5px">${markHtml(k, 'lg')}${EN_MODE ? l[1] : l[0]}</span>`).join('')}</div>
    </div>
    <h2>${sel.toLocaleDateString(LOCALE(), { weekday: 'long', day: 'numeric', month: 'long' })} <span class="muted" style="font-size:.72em;font-weight:600">· ${WDG.kw(sel, EN_MODE)}</span></h2>
    ${selEv.length ? selEv.map((ev, i) => { const dt = eventDetail(ev); return `<div class="card">
        <div class="eyebrow" ${ev.kind === 'history' ? `style="color:${LCOL[ev.col]}"` : ''}>${ev.kind === 'history' ? (HIST_LABEL[ev.col] || HIST_LABEL.event)[2] + ' ' + (EN_MODE ? (HIST_LABEL[ev.col] || HIST_LABEL.event)[1] : (HIST_LABEL[ev.col] || HIST_LABEL.event)[0]) : { fest: 'Fest', gedenk: 'Gedenktag', antiphon: 'Adventsruf' }[ev.kind]}</div>
        <div style="font-family:var(--serif);font-size:1.35em;margin:6px 0">${esc(ev.t)}</div>
        ${dt && dt.place ? `<div class="muted" style="font-size:.85em">📍 ${esc(dt.place)}</div>` : ''}
        <p style="line-height:1.6">${esc(dt ? dt.story : ev.info)}</p>
        ${dt && dt.b ? readButton(`${BOOKS[dt.b - 1]} ${dt.c}`) : ''}
        <button class="btn full" style="margin-top:10px" data-ask="${i}">✨ Von der Bibel-KI genauer erklären lassen</button></div>`; }).join('')
      : '<div class="card muted">Kein besonderes Fest an diesem Tag. Wähle einen Tag mit Punkt oder Kreuz.</div>'}
    <button class="btn full" id="calSub" style="margin-top:12px">📅 ${EN_MODE ? 'Add to my calendar' : 'In meinen Kalender'}</button>
    <h2>Als Nächstes</h2>
    <div class="card">${upcoming.map(x => `<button class="list-item" data-go="${+x.d}">${markHtml(markOf(x), 'lg')}<div class="grow"><b>${esc(x.t)}</b><small>${x.d.toLocaleDateString(LOCALE(), { weekday: 'short', day: 'numeric', month: 'long' })}</small></div><span class="chev">›</span></button>`).join('')}</div>
  </div>`;
  $('#calSub').onclick = calSubscribe;
  $('#prevM').onclick = () => { calState.m--; if (calState.m < 0) { calState.m = 11; calState.y--; } PAGES.kalender(); };
  $('#nextM').onclick = () => { calState.m++; if (calState.m > 11) { calState.m = 0; calState.y++; } PAGES.kalender(); };
  document.querySelectorAll('.cal-day').forEach(b => b.onclick = () => { calState.sel = new Date(y, m, +b.dataset.d); PAGES.kalender(); });
  document.querySelectorAll('[data-go]').forEach(b => b.onclick = () => { const d = new Date(+b.dataset.go); calState = { y: d.getFullYear(), m: d.getMonth(), sel: d }; PAGES.kalender(); });
  document.querySelectorAll('[data-ask]').forEach(b => b.onclick = () => { const ev = selEv[+b.dataset.ask]; go('ki', { ask: EN_MODE ? `Explain simply and in detail what “${window.T ? T(ev.t) : ev.t}” is about, what happened back then and what it means for us today.` : `Erkläre mir einfach und ausführlich, worum es bei „${ev.t}“ geht, was damals passiert ist und was es für uns heute bedeutet.` }); });
};

// ---------- WACHSEN ----------
function tasksToday(at = Date.now()) {
  const n = Math.floor(at / 864e5 + 1 / 24), pool = CONTENT.tasks;
  const group = t => t.k.startsWith('read') ? 0 : t.k.startsWith('act') ? 2 : 1;
  return [0, 1, 2].map(g => { const l = pool.filter(t => group(t) === g); return l[(n * [7, 5, 11][g]) % l.length]; });
}
PAGES.wachsen = async () => {
  await content();
  const lvl = Game.level(), ranks = CONTENT.ranks, r = ranks[lvl - 1], next = ranks[lvl];
  const prog = next ? Math.min(1, Math.max(0, (Game.d.xp - r.xp) / (next.xp - r.xp))) : 1;
  const done = Game.d.done[Game.today()] || [], tasks = tasksToday();
  const quizDone = Game.d.once['quiz.' + Game.today()];
  $('#main').innerHTML = `<div class="page">
    <div class="row" style="justify-content:space-between"><h1>Näher zu Jesus finden</h1>
      <button class="chip" id="flame" style="font-size:1em">🔥 ${Game.streakNow()}</button></div>
    <div class="card hero" id="rankCard" style="cursor:pointer">
      <div class="row" style="justify-content:space-between;align-items:flex-start"><div class="eyebrow">Rang ${lvl} von ${RANKS().length}</div><div class="rank-sum"><b>🌱 ${Game.num()}</b><small>${EN_MODE ? 'seeds in total' : 'Senfkörner insgesamt'}</small></div></div>
      <div style="font-family:var(--serif);font-size:1.6em;margin:6px 0 2px">${esc(r.n)}</div>
      <div class="muted" style="font-size:.88em">${esc(r.d)}</div>
      <div class="bar"><i style="width:${Math.round(prog * 100)}%"></i></div>
      <div class="row rank-line"><span class="gold">${EN_MODE ? 'Today' : 'Heute'}: ${Game.todaySeeds()} ${EN_MODE ? 'mustard seeds' : 'Senfkörner'}</span><span class="muted">${next && Game.d.xp < next.xp ? `noch ${Game.num(next.xp - Game.d.xp)} bis ${esc(next.n)}` : next ? '' : 'Höchster Rang erreicht'}</span></div>
    </div>${finalCard()}
    <h2>Aufgaben für heute</h2>
    <div class="card">${tasks.map((t, i) => `<button class="list-item task ${done.includes(t.id) ? 'done' : ''}" data-t="${i}">
        <span class="tick">${done.includes(t.id) ? '✓' : ''}</span><div class="grow"><b>${esc(t.t)}</b><small>${esc(t.s)} · +60</small></div><span class="chev">›</span></button>`).join('')}
      <div class="muted" style="font-size:.8em;margin-top:8px">${done.length === 3 ? (EN_MODE ? '🎉 All 3 done – 200 mustard seeds in total!' : '🎉 Alle 3 geschafft – zusammen 200 Senfkörner!') : 'Antippen, lesen oder tun – dann gedrückt halten zum Abhaken.'}</div></div>
    <details class="rank-fold"><summary><span>⛰ Alle 40 Ränge</span><small>Du bist Rang ${lvl} · ${esc(r.n)}</small><i class="chev">›</i></summary>
      <div class="rank-list">${ranks.map(x => `<button data-rk="${x.l}" class="${x.l === lvl ? 'cur' : x.l < lvl ? 'done' : 'lock'}"><span class="rk-n">${x.l < lvl ? '✓' : x.l}</span><div class="grow"><b>${esc(x.n)}</b><small>${esc(x.d)}</small></div><span class="rk-xp">${x.l === lvl ? 'Du bist hier' : x.l < lvl ? 'erreicht' : x.xp.toLocaleString(EN_MODE ? 'en' : 'de') + ' 🌱'}</span></button>`).join('')}</div></details>
    <h2>Mehr</h2>
    <div class="grid2">
      <button class="tile" style="--tint:#B8A8F0" id="quizBtn"><span class="dot">?</span><div><b>Quiz des Tages</b><br><small>${quizDone ? 'Heute geschafft ✓' : '5 Fragen · +5 richtig, −3 falsch'}</small></div></button>
      <button class="tile" style="--tint:#E6BE85" id="gamesBtn"><span class="dot">🎮</span><div><b>Spiele</b><br><small>Puzzle, Bücher, Kerzen</small></div></button>
      <button class="tile" style="--tint:#9CC5A1" id="ranksBtn"><span class="dot">⛰</span><div><b>Alle 40 Ränge</b><br><small>Mit biblischen Vorbildern</small></div></button>
      <button class="tile" style="--tint:#F0A6B5" id="rewardsBtn"><span class="dot">🏅</span><div><b>Belohnungen</b><br><small>Abzeichen & Kerzen</small></div></button>
    </div></div>`;
  document.querySelectorAll('.task').forEach(b => b.onclick = () => openTask(tasks[+b.dataset.t]));
  $('#flame').onclick = () => sheet(`<h1 style="margin-top:0">🔥 ${Game.streakNow()} ${Game.streakNow() === 1 ? 'Tag' : 'Tage'} in Folge</h1><p>Die Flamme zählt, an wie vielen Tagen hintereinander du etwas mit Gott erlebt hast – eine Aufgabe, ein Gebet, das Quiz oder die Bibel-KI. Bester Wert: <b>${Game.d.best || 0}</b> Tage.</p>
    <div class="card"><div style="font-family:var(--serif);font-size:1.1em;line-height:1.6">${EN_MODE ? "“And let us not be weary in well doing: for in due season we shall reap, if we faint not.”" : "„Lasset uns aber Gutes tun und nicht müde werden; denn zu seiner Zeit werden wir auch ernten ohne Aufhören.“"}</div><div class="muted" style="font-size:.82em;margin-top:6px">Galater 6,9 (Luther 1912)</div></div>`);
  $('#rankCard').onclick = () => rankInfo(r);
  document.querySelectorAll('[data-rk]').forEach(b => b.onclick = () => rankInfo(ranks[+b.dataset.rk - 1]));
  $('#ranksBtn').onclick = showRanks; const fb = $('#finalBtn'); if (fb) fb.onclick = finalTest;
  $('#quizBtn').onclick = () => go('quiz');
  $('#gamesBtn').onclick = () => go('spiele');
  $('#rewardsBtn').onclick = () => go('belohnungen');
};
function rankInfo(r) {
  const i = r.info || {};
  sheet(`<div class="eyebrow">Rang ${r.l}</div><h1 style="margin:6px 0">${esc(r.n)}</h1><p class="muted">${esc(r.d)} · ab ${r.xp.toLocaleString(EN_MODE ? "en" : "de")} Senfkörnern</p>
    ${i.meaning ? `<div class="card"><b>Was bedeutet das?</b><p style="line-height:1.6">${esc(i.meaning)}</p></div>
    <div class="card"><div class="eyebrow">Biblisches Vorbild</div><div style="font-family:var(--serif);font-size:1.25em;margin:6px 0">${esc(i.person)}</div><p style="line-height:1.6">${esc(i.story)}</p>${readButton(i.ref)}</div>` : ''}`);
}
// ---------- Abschlusstest: Rang 39 → 40 ----------
function finalCard(all) {
  const F = Game.FINAL, lvl = Game.level(), top = CONTENT.ranks[39], left = Math.max(0, top.xp - Game.d.xp).toLocaleString(EN_MODE ? 'en' : 'de');
  if (Game.d.final || (lvl < 30 && !all)) return '';
  return `<div class="card" style="border-color:color-mix(in srgb,var(--gold) 45%,transparent)"><b>${Game.finalReady() ? '🎓' : '🔒'} ${EN_MODE ? 'Final test · from rank 39 to 40' : 'Abschlusstest · von Rang 39 zu 40'}</b>
    <p class="muted" style="font-size:.88em;line-height:1.5;margin:6px 0">${Game.finalReady() ? (EN_MODE ? `You have enough seeds! Answer ${F.pass} of ${F.n} questions from the prophet quiz correctly and you become “${top.n}”. Reward: +300 seeds.` : `Du hast genug Senfkörner! Beantworte ${F.pass} von ${F.n} Fragen aus dem Propheten-Quiz richtig, dann wirst du „${top.n}“. Belohnung: +300 Senfkörner.`) : (EN_MODE ? `Opens at the end of rank 39, at ${top.xp.toLocaleString('en')} seeds. ${left} to go.` : `Öffnet sich am Ende von Rang 39, bei ${top.xp.toLocaleString('de')} Senfkörnern. Noch ${left}.`)}</p>
    ${Game.finalReady() ? `<button class="btn full" id="finalBtn">${EN_MODE ? 'Start the test' : 'Test starten'}</button>` : ''}</div>`;
}
async function finalTest() {
  const F = Game.FINAL, wait = store.get('finalLast', 0) + F.wait - Date.now(), back = `<button class="btn small ghost" id="back">‹ Wachsen</button>`;
  if (!Game.finalReady()) return PAGES.wachsen();
  if (wait > 0) return toast(EN_MODE ? `Next attempt in ${Math.ceil(wait / 60000)} min.` : `Nächster Versuch in ${Math.ceil(wait / 60000)} Min.`);
  const pool = await prophetPool(), qs = shuf(pool).slice(0, F.n).map(q => { const o0 = EN_MODE ? q.o_en : q.o, o = shuf(o0); return { q: EN_MODE ? q.q_en : q.q, w: EN_MODE ? q.r_en : q.r, o, c: o.indexOf(o0[0]) }; }); let i = 0, ok = 0;
  const step = () => {
    if (i >= qs.length) {
      const pass = ok >= F.pass; store.set('finalLast', Date.now());
      if (pass) { Game.d.final = 1; Game.d.maxLvl = 40; Game.d.xp += 300; Game.count('final'); }
      $('#main').innerHTML = `<div class="page" style="text-align:center"><div style="font-size:3.4em;margin-top:30px">${pass ? '👑' : '📖'}</div><h1>${EN_MODE ? `${ok} of ${qs.length} correct` : `${ok} von ${qs.length} richtig`}</h1>
        <p class="sub">${pass ? (EN_MODE ? 'Passed! You have reached rank 40: Prophet.' : 'Bestanden! Du hast Rang 40 erreicht: Prophet.') : (EN_MODE ? `You need ${F.pass}. Practise in the prophet quiz and try again in 10 minutes.` : `Du brauchst ${F.pass}. Übe im Propheten-Quiz und versuch es in 10 Minuten noch einmal.`)}</p><button class="btn full" id="back">${EN_MODE ? 'Back to Grow' : 'Zurück zu Wachsen'}</button></div>`;
      $('#back').onclick = () => go('wachsen'); return;
    }
    const q = qs[i];
    $('#main').innerHTML = `<div class="page">${back}<div class="row" style="justify-content:space-between;margin-top:12px"><span class="eyebrow">${EN_MODE ? 'Final test' : 'Abschlusstest'} · ${i + 1}/${qs.length}</span><b class="gold">${ok} ✓</b></div>
      <div class="bar" style="margin:8px 0 16px"><i style="width:${i / qs.length * 100}%"></i></div><div class="card"><div style="font-size:1.25em;font-weight:600;margin:4px 0 16px">${esc(q.q)}</div>${q.o.map((o, n) => `<button class="btn ghost full" style="justify-content:flex-start;text-align:left;margin-top:8px" data-a="${n}">${esc(o)}</button>`).join('')}<div id="qa"></div></div></div>`;
    $('#back').onclick = () => { if (confirm(EN_MODE ? 'Stop the test? It starts over next time.' : 'Test abbrechen? Beim nächsten Mal beginnt er von vorn.')) go('wachsen'); };
    pickConfirm(document.querySelectorAll('[data-a]'), b => {
      const a = +b.dataset.a, right = a === q.c; if (right) ok++;
      document.querySelectorAll('[data-a]').forEach(x => { x.disabled = true; const n = +x.dataset.a; if (n === q.c) x.classList.add('right'); else if (n === a) x.classList.add('wrong'); });
      $('#qa').innerHTML = `<p style="margin:16px 0 0;font-weight:700" class="${right ? 'ok' : 'no'}">${right ? (EN_MODE ? 'Correct!' : 'Richtig!') : (EN_MODE ? 'Not quite.' : 'Leider falsch.')} <span class="muted">${esc(q.w)}</span></p><button class="btn full" style="margin-top:10px" id="qn">${i + 1 < qs.length ? (EN_MODE ? 'Next' : 'Weiter') : (EN_MODE ? 'See result' : 'Auswerten')}</button>`;
      $('#qn').onclick = () => { i++; step(); }; $('#qn').scrollIntoView({ block: 'nearest', behavior: 'smooth' });
    });
  };
  step();
}
/** Alle Fragen über Jesus und die Propheten – das größte Quiz der App */
async function prophetPool() { const [a, b, c] = await Promise.all(['prophet_quiz', 'daily_quiz', 'quiz_hard'].map(load)); return [...a.map(q => ({ ...q, key: 'p' + q.id })), ...b.filter(q => q.p).map(q => ({ ...q, key: 'd' + q.id })), ...c.filter(q => q.p).map(q => ({ ...q, key: 'q' + q.id }))]; }
// ---------- Licht der Welt: ein Zähler für App und Widgets ----------
const Candle = {
  n: () => store.get('candles', 0),
  add(k = 1) { store.set('candles', this.n() + k); this.settle(); },
  /** Je 10 Kerzen 1 Senfkorn, höchstens 10 am Tag – auch wenn im Widget getippt wurde */
  settle() { const b = Math.floor(this.n() / 10); let p = store.get('candlePaid10', null); if (p === null) p = Math.max(0, b - (this.n() % 10 ? 0 : 1)); let g = 0; while (p < b) { p++; if (g++ < 10) Game.win(); } store.set('candlePaid10', p); }
};
window.addEventListener('storage', e => { if (e.key !== 'jbv.candles') return; Candle.settle(); if ($('#flameBtn')) PAGES.spiele({ g: 'candle' }); });
function showRanks() {
  const lvl = Game.level();
  sheet(`<h1 style="margin-top:0">Alle 40 Ränge</h1><p class="sub">Antippen für Bedeutung und biblisches Vorbild</p><p class="muted" style="font-size:.85em">${EN_MODE ? 'Prophet takes 40,000 seeds – about 6 to 7 months with the three daily tasks.' : 'Bis zum Propheten sind es 40.000 Senfkörner – mit den drei Tagesaufgaben etwa 6 bis 7 Monate.'}</p>${finalCard(true).replace('id="finalBtn"', 'id="finalBtn2"')}
    <div class="card">${CONTENT.ranks.map(r => `<button class="list-item" data-r="${r.l}"><b style="width:28px" class="${r.l <= lvl ? 'gold' : 'muted'}">${r.l}</b><div class="grow"><b>${esc(r.n)}</b><small>${esc(r.d)}</small></div><span class="muted" style="font-size:.8em">${r.l <= lvl ? '✓' : r.xp}</span></button>`).join('')}</div>`);
  const f2 = $('#finalBtn2'); if (f2) f2.onclick = () => { closeSheet(); go('wachsen'); setTimeout(finalTest, 300); };
  document.querySelectorAll('[data-r]').forEach(b => b.onclick = () => rankInfo(CONTENT.ranks[+b.dataset.r - 1]));
}
async function openTask(t) {
  const done = (Game.d.done[Game.today()] || []).includes(t.id);
  const finish = () => {
    const list = Game.d.done[Game.today()] = Game.d.done[Game.today()] || [];
    if (!list.includes(t.id)) list.push(t.id);
    Game.save(); Game.award(60, 'task.' + t.id + '.' + Game.today(), 'task');
    if (t.k.startsWith('read')) Game.count('read'); if (t.k.startsWith('still')) Game.count('still');
    if (list.length >= 3) setTimeout(() => Game.award(20, 'all3.' + Game.today()), 1600);
    closeSheet(); PAGES.wachsen();
  };
  const [type, a, b] = t.k.split(':');
  let body = '';
  if (type === 'read') {
    const books = await bible(S.tr); const ch = books[+a - 1][+b - 1] || [];
    const nextC = Math.min(+b + 1, books[+a - 1].length);
    body = `<div class="verses">${ch.map((x, i) => `<p><sup>${verseNo(S.tr, +a, +b, i + 1)}</sup>${esc(cleanBibleText(x))}</p>`).join('')}</div>
      <button class="btn ghost full" id="readOnTask" style="margin-top:10px">📖 ${L('Direkt weiterlesen – nächstes Kapitel', 'Keep reading – next chapter')}</button>`;
    setTimeout(() => { const r = $('#readOnTask'); if (r) r.onclick = () => { closeSheet(); go('bibel', { b: +a, c: nextC, v: null }); }; }, 0);
  } else if (type === 'pray') {
    const ps = (await load('prayers')).filter(p => p.cat === a); const p = ps[dayIndex() % ps.length];
    body = p ? `<div class="eyebrow">${esc(p.t_de)}</div><div class="prayer-text" style="margin-top:10px">${esc(p.de)}</div>${readButton(p.s_de)}` : '';
  } else if (type === 'still') {
    const min = +a || 3;
    body = `<p style="line-height:1.6">${esc(t.d || 'Werde ruhig. Atme tief. Sei einfach da – vor Gott.')}</p><div class="card still-box"><div class="still-ring"><div><div id="still" style="font-size:2.4em;font-weight:700" class="gold">${min}:00</div></div></div><button class="btn ghost full" id="stillGo">Stille starten</button></div>`;
  } else body = `<p style="line-height:1.7;font-size:1.05em">${esc(t.d || t.s)}</p>${t.s && findPassage(t.s) ? readButton(t.s) : ''}`;
  sheet(`<div class="eyebrow">Aufgabe für heute</div><h1 style="margin:6px 0 14px">${esc(t.t)}</h1>${body}
    <div style="position:sticky;bottom:0;padding-top:14px">${done ? `<div class="btn ghost full" style="height:auto;white-space:normal">✓ ${L('Geschafft! Bis morgen kannst du es dir so oft ansehen, wie du willst.', 'Done! You can look at it as often as you like until tomorrow.')}</div>` : holdButton('holdDone', 'Gedrückt halten: Erledigt', finish)}</div>`);
  const sg = $('#stillGo'); if (sg) sg.onclick = () => { let s = (+a || 3) * 60; sg.closest('.still-box').classList.add('run'); sg.remove(); const iv = setInterval(() => { s--; const el = $('#still'); if (!el || s < 0) { if (el) el.closest('.still-box').classList.remove('run'); return clearInterval(iv); } el.textContent = Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); }, 1000); };
}

// ---------- QUIZ ----------
// Tagesquiz: Jeder Tag bekommt 5 eigene Fragen. Erst wenn alle Fragen dran waren, beginnt eine neu gemischte Runde.
function dailyFive(d = new Date()) {
  const all = CONTENT.quiz, per = Math.floor(all.length / 5), day = Math.floor(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 864e5);
  const cycle = Math.floor(day / per), pos = day % per, order = all.map((_, i) => i);
  let x = (cycle * 7919 + 17) % 233280; const rnd = () => (x = (x * 9301 + 49297) % 233280) / 233280;
  for (let i = order.length - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [order[i], order[j]] = [order[j], order[i]]; }
  return order.slice(pos * 5, pos * 5 + 5).map(i => all[i]);
}
PAGES.quiz = async () => {
  await content();
  const qs = dailyFive(), answers = []; let idx = 0;
  const step = () => {
    if (idx >= qs.length) return review();
    const q = qs[idx];
    $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ Wachsen</button><h1>Quiz des Tages</h1>
      <div class="bar" style="margin:8px 0 16px"><i style="width:${idx / qs.length * 100}%"></i></div>
      <div class="card"><div class="eyebrow">Frage ${idx + 1} von ${qs.length}</div><div style="font-size:1.25em;font-weight:600;margin:10px 0 16px">${esc(q.q)}</div>
      ${q.o.map((o, i) => `<button class="btn ghost full" style="justify-content:flex-start;margin-top:8px" data-a="${i}">${esc(o)}</button>`).join('')}</div></div>`;
    $('#back').onclick = () => go('wachsen');
    pickConfirm(document.querySelectorAll('[data-a]'), b => {
      const a = +b.dataset.a; answers.push(a);
      document.querySelectorAll('[data-a]').forEach(x => { x.disabled = true; const k = +x.dataset.a; if (k === q.c) x.classList.add('right'); else if (k === a) x.classList.add('wrong'); });
      setTimeout(() => { if (!b.isConnected) return; idx++; step(); }, 900); // schon weitergetippt? Dann nichts überschreiben
    });
  };
  const review = () => {
    const score = qs.filter((q, i) => answers[i] === q.c).length;
    $('#main').innerHTML = `<div class="page"><h1>${score} von ${qs.length} richtig</h1><p class="sub">Lies die Auflösung in Ruhe – tippe auf „Nachlesen“, um die Stelle in der Bibel zu öffnen.</p>
      ${qs.map((q, i) => { const ok = answers[i] === q.c; return `<div class="card"><div class="row" style="align-items:flex-start"><span class="${ok ? 'ok' : 'no'}" style="font-size:1.2em">${ok ? '✔' : '✘'}</span><b style="flex:1">${esc(q.q)}</b></div>
        ${ok ? '' : `<div class="ans wrong">Deine Antwort: ${esc(q.o[answers[i]])}</div>`}<div class="ans right">Richtig: ${esc(q.o[q.c])}</div>${q.w ? readButton(q.w) : ''}</div>`; }).join('')}
      <button class="btn full" style="margin-top:16px" id="fin">Ich habe alles gelesen – Quest abschließen</button></div>`;
    $('#fin').onclick = () => { const pts = score * 5 - (qs.length - score) * 3; const ok = Game.award(pts, 'quiz.' + Game.today(), 'quiz'); if (!ok) toast('Heute schon geschafft – morgen gibt es neue Fragen.'); else toast((pts >= 0 ? '+' : '') + pts + ' Senfkörner (' + score + ' richtig, ' + (qs.length - score) + ' falsch)'); go('wachsen'); };
  };
  step();
};

// ---------- SPIELE ----------
const CANDLES = [['gold', 'Gold', '#F2C14E', 1], ['weiss', 'Weiß', '#F5F1E6', 2], ['rot', 'Rot', '#E8584A', 4], ['blau', 'Blau', '#6FB7F2', 6], ['gruen', 'Grün', '#6EE7A0', 9], ['lila', 'Lila', '#C59BF5', 12]];
const candleColor = () => (CANDLES.find(c => c[0] === store.get('candle', 'gold')) || CANDLES[0])[2];
let gameRun = 0;
PAGES.spiele = async (opts = {}) => {
  const gid = ++gameRun;
  await content();
  const back = `<button class="btn small ghost back-btn" id="back">‹ Zurück zu den Spielen${DESK ? ' <span class="muted">(Esc)</span>' : ''}</button>`;
  const bindBack = () => { const b = $('#back'); if (b) b.onclick = () => PAGES.spiele(); };
  if (opts.g === 'puzzle') {
    const vs = CONTENT.gameVerses, v = vs[(opts.i ?? dayIndex()) % vs.length], words = v.t.split(' ');
    const pool = words.map((w, i) => [i, w]).sort(() => Math.random() - .5); const placed = [];
    const draw = () => {
      $('#main').innerHTML = `<div class="page">${back}<h1>Vers-Puzzle</h1><p class="gold">${esc(v.r)}</p>
        <div class="card" style="min-height:90px;font-family:var(--serif);font-size:1.15em;line-height:1.6">${placed.map(w => esc(w)).join(' ') || '<span class="muted">Tippe die Wörter in der richtigen Reihenfolge …</span>'}</div>
        <div class="chips" style="flex-wrap:wrap;margin-top:12px">${pool.map(([i, w], k) => `<button class="chip" data-k="${k}">${esc(w)}</button>`).join('')}</div>
        ${placed.length === words.length ? `<div class="card" style="margin-top:12px"><b class="ok">✔ Richtig! Gut gemacht.</b></div><button class="btn full" id="nextV" style="margin-top:10px">Nächster Vers</button>` : ''}</div>`;
      bindBack();
      document.querySelectorAll('[data-k]').forEach(b => b.onclick = () => {
        const [i, w] = pool[+b.dataset.k];
        if (w === words[placed.length]) { placed.push(w); pool.splice(+b.dataset.k, 1); if (placed.length === words.length) Game.win(); draw(); }
        else { b.classList.add('shake'); setTimeout(() => b.classList.remove('shake'), 400); }
      });
      const n = $('#nextV'); if (n) n.onclick = () => PAGES.spiele({ g: 'puzzle', i: (opts.i ?? dayIndex()) + 1 });
    };
    return draw();
  }
  if (opts.g === 'books') {
    const start = Math.floor(Math.random() * 60), target = Array.from({ length: 6 }, (_, i) => start + i), shuffled = target.slice().sort(() => Math.random() - .5); let next = 0;
    const draw = () => {
      $('#main').innerHTML = `<div class="page">${back}<h1>Bücher ordnen</h1><p class="sub">Tippe diese 6 Bücher in der Reihenfolge an, in der sie in der Bibel stehen.</p>
        <div class="card">${shuffled.map(b => { const d = target.indexOf(b) < next; return `<button class="list-item" data-b="${b}" ${d ? 'disabled' : ''}><div class="grow ${d ? 'muted' : ''}"><b>${BOOKS[b]}</b></div>${d ? '<span class="ok">✔</span>' : ''}</button>`; }).join('')}</div>
        ${next === 6 ? '<div class="card"><b class="ok">✔ Alles in der richtigen Reihenfolge!</b></div><button class="btn full" id="again" style="margin-top:10px">Neue Runde</button>' : ''}</div>`;
      bindBack();
      document.querySelectorAll('[data-b]').forEach(x => x.onclick = () => { if (+x.dataset.b === target[next]) { next++; if (next === 6) Game.win(2); draw(); } else { x.classList.add('shake'); setTimeout(() => x.classList.remove('shake'), 400); } });
      const a = $('#again'); if (a) a.onclick = () => PAGES.spiele({ g: 'books' });
    };
    return draw();
  }
  if (opts.g === 'candle') {
    const vs = CONTENT.gameVerses;
    const draw = () => {
      const n = store.get('candles', 0), v = vs[Math.floor(n / 10) % vs.length];
      $('#main').innerHTML = `<div class="page" style="text-align:center">${back}<h1>Licht der Welt</h1><p class="muted" style="margin-bottom:2px">${n} Kerzen angezündet</p><p class="gold" style="margin-top:0;font-size:.88em">${EN_MODE ? '1 seed per 10 candles, up to 10 a day' : 'Je 10 Kerzen 1 Senfkorn, bis zu 10 am Tag'}</p>
        <button id="flameBtn" class="big-flame" style="color:${candleColor()}">🕯️</button>
        <div style="font-size:1.4em;letter-spacing:4px;margin:10px 0">${Array.from({ length: 10 }, (_, i) => i < n % 10 ? '🔥' : '·').join('')}</div>
        ${n >= 10 ? `<div class="card"><div style="font-family:var(--serif);font-size:1.15em">„${esc(v.t)}“</div><div class="gold" style="font-size:.85em;margin-top:6px">${esc(v.r)}</div></div>` : ''}</div>`;
      bindBack();
      $('#flameBtn').onclick = () => { Candle.add(); draw(); };
    };
    return draw();
  }
  if (opts.g === 'memory') {
    const ALL = [['Noah', 'Arche', '1. Mose 6'], ['Mose', 'Zehn Gebote', '2. Mose 20'], ['David', 'Goliat', '1. Samuel 17'], ['Daniel', 'Löwengrube', 'Daniel 6'],
      ['Jona', 'Großer Fisch', 'Jona 2'], ['Josef', 'Bunter Rock', '1. Mose 37'], ['Zachäus', 'Maulbeerbaum', 'Lukas 19'], ['Elia', 'Feuriger Wagen', '2. Könige 2'],
      ['Paulus', 'Damaskus', 'Apostelgeschichte 9'], ['Abraham', 'Sterne zählen', '1. Mose 15'], ['Lazarus', 'Aus dem Grab', 'Johannes 11'], ['Petrus', 'Hahnenschrei', 'Lukas 22'],
      ['Johannes der Täufer', 'Jordan', 'Markus 1'], ['Rut', 'Ährenfeld', 'Rut 2']];
    const pairs = ALL.slice().sort(() => Math.random() - .5).slice(0, 6);
    const cards = pairs.flatMap((p, i) => [{ i, t: p[0], who: 1 }, { i, t: p[1], who: 0 }]).sort(() => Math.random() - .5);
    let open = [], found = new Set(), tries = 0, lock = false;
    const draw = () => {
      const done = found.size === pairs.length;
      $('#main').innerHTML = `<div class="page">${back}<h1>Bibel-Memory</h1><p class="sub">Finde die Paare: Person und was zu ihr gehört. ${tries} Versuche</p>
        <div class="mem-grid">${cards.map((c, k) => { const up = open.includes(k) || found.has(c.i); return `<button class="mem ${up ? 'up' : ''} ${found.has(c.i) ? 'ok' : ''}" data-m="${k}" ${found.has(c.i) ? 'disabled' : ''}>${up ? `<span class="${c.who ? 'gold' : ''}">${esc(c.t)}</span>` : '✝'}</button>`; }).join('')}</div>
        ${done ? `<div class="card" style="margin-top:12px"><b class="ok">✔ Alle Paare gefunden – in ${tries} Versuchen!</b><div class="fine" style="margin-top:8px">${pairs.map(p => `${esc(p[0])} – ${esc(p[1])} <span class="muted">(${esc(p[2])})</span>`).join('<br>')}</div></div><button class="btn full" id="again" style="margin-top:10px">Neue Runde</button>` : ''}</div>`;
      bindBack();
      document.querySelectorAll('[data-m]').forEach(b => b.onclick = () => {
        const k = +b.dataset.m; if (lock || open.includes(k)) return; open.push(k);
        if (open.length === 2) {
          tries++; const [a, c] = open.map(x => cards[x]);
          if (a.i === c.i) { found.add(a.i); open = []; if (found.size === pairs.length) Game.win(); }
          else { lock = true; setTimeout(() => { open = []; lock = false; if (gid !== gameRun || !document.querySelector('.mem-grid')) return; draw(); }, 900); }
        }
        draw();
      });
      const a = $('#again'); if (a) a.onclick = () => PAGES.spiele({ g: 'memory' });
    };
    return draw();
  }
  if (opts.g === 'wer') {
    const P = [['Mose', '2. Mose 3', ['Ich wurde als Baby in einem Körbchen am Nil gefunden.', 'Gott sprach aus einem brennenden Dornbusch zu mir.', 'Ich führte das Volk Israel aus Ägypten.']],
      ['David', '1. Samuel 17', ['Ich war Hirte und spielte Harfe.', 'Ich besiegte einen Riesen mit einer Schleuder.', 'Später wurde ich König von Israel.']],
      ['Noah', '1. Mose 6', ['Ich lebte in einer Zeit voller Gewalt.', 'Gott gab mir den Auftrag, ein großes Schiff zu bauen.', 'Nach der Flut sah ich den Regenbogen.']],
      ['Petrus', 'Lukas 22', ['Ich war Fischer am See Genezareth.', 'Ich ging Jesus auf dem Wasser entgegen.', 'Ich verleugnete Jesus dreimal, bevor der Hahn krähte.']],
      ['Paulus', 'Apostelgeschichte 9', ['Zuerst verfolgte ich die Christen.', 'Auf dem Weg nach Damaskus begegnete mir Jesus.', 'Ich schrieb viele Briefe, zum Beispiel an die Römer.']],
      ['Jona', 'Jona 1', ['Gott schickte mich nach Ninive.', 'Ich floh mit einem Schiff in die andere Richtung.', 'Ein großer Fisch verschluckte mich.']],
      ['Daniel', 'Daniel 6', ['Ich lebte als junger Mann in Babylon.', 'Ich deutete die Träume des Königs.', 'Gott bewahrte mich in der Löwengrube.']],
      ['Josef', '1. Mose 37', ['Ich hatte elf Brüder.', 'Meine Brüder verkauften mich nach Ägypten.', 'Später wurde ich ein mächtiger Mann beim Pharao.']],
      ['Zachäus', 'Lukas 19', ['Ich war Oberzöllner in Jericho.', 'Ich war klein und stieg auf einen Baum.', 'Jesus kehrte in meinem Haus ein.']],
      ['Rut', 'Rut 1', ['Ich stammte aus Moab.', 'Ich sagte: Wo du hingehst, da will ich auch hingehen.', 'Ich wurde die Urgroßmutter von König David.']],
      ['Maria', 'Lukas 1', ['Der Engel Gabriel besuchte mich.', 'Ich war mit Josef verlobt.', 'Ich brachte Jesus in Bethlehem zur Welt.']],
      ['Abraham', '1. Mose 15', ['Gott rief mich, meine Heimat zu verlassen.', 'Gott versprach mir Nachkommen so zahlreich wie die Sterne.', 'Mein Sohn hieß Isaak.']],
      ['Elia', '2. Könige 2', ['Raben brachten mir Brot und Fleisch.', 'Auf dem Berg Karmel fiel Feuer vom Himmel.', 'Ich fuhr in einem feurigen Wagen zum Himmel.']],
      ['Johannes der Täufer', 'Markus 1', ['Ich trug ein Gewand aus Kamelhaaren.', 'Ich aß Heuschrecken und wilden Honig.', 'Ich taufte Jesus im Jordan.']]];
    const order = P.map((_, i) => i).sort(() => Math.random() - .5).slice(0, 5); let q = 0, hints = 1, score = 0, picked = null;
    const draw = () => {
      if (q >= order.length) {
        $('#main').innerHTML = `<div class="page">${back}<h1>Wer bin ich?</h1><div class="card"><b class="ok">Fertig – ${score} von ${order.length * 3} Punkten</b><p class="muted">Je weniger Hinweise du brauchst, desto mehr Punkte.</p></div><button class="btn full" id="again">Neue Runde</button></div>`;
        bindBack(); $('#again').onclick = () => PAGES.spiele({ g: 'wer' }); if (score >= 8) Game.win(2); return;
      }
      const [name, ref, hs] = P[order[q]];
      const choices = [name, ...P.filter(p => p[0] !== name).sort(() => Math.random() - .5).slice(0, 3).map(p => p[0])].sort();
      $('#main').innerHTML = `<div class="page">${back}<h1>Wer bin ich?</h1><p class="sub">Person ${q + 1} von ${order.length} · ${score} Punkte</p>
        <div class="card">${hs.slice(0, picked ? 3 : hints).map((h, i) => `<p style="font-family:var(--serif);font-size:1.1em;margin:6px 0">${i + 1}. ${esc(h)}</p>`).join('')}
        ${!picked && hints < 3 ? '<button class="btn small ghost" id="hint" style="margin-top:6px">Noch ein Hinweis</button>' : ''}</div>
        <div class="card">${choices.map(c => `<button class="list-item ${picked ? (c === name ? 'right' : c === picked ? 'wrong' : '') : ''}" data-c="${esc(c)}" ${picked ? 'disabled' : ''}><div class="grow"><b>${esc(c)}</b></div></button>`).join('')}</div>
        ${picked ? `<button class="btn ghost full" id="read" style="margin-bottom:8px">📖 Nachlesen: ${esc(ref)}</button><button class="btn full" id="nx">Weiter</button>` : ''}</div>`;
      bindBack();
      const h = $('#hint'); if (h) h.onclick = () => { hints++; draw(); };
      pickConfirm(document.querySelectorAll('[data-c]'), b => { picked = b.dataset.c; if (picked === name) score += 4 - hints; draw(); });
      const r = $('#read'); if (r) r.onclick = () => { const p = findPassage(ref); if (p) showPassage(p); };
      const n = $('#nx'); if (n) n.onclick = () => { q++; hints = 1; picked = null; draw(); };
    };
    return draw();
  }
  if (opts.g === 'luecke') {
    const vs = CONTENT.gameVerses.slice().sort(() => Math.random() - .5).slice(0, 5);
    const clean = w => w.replace(/[.,;:!?„“"()]/g, '');
    const allWords = [...new Set(CONTENT.gameVerses.flatMap(v => v.t.split(' ').map(clean)).filter(w => w.length >= 4))];
    let q = 0, score = 0, picked = null, cur = null;
    const next = () => {
      const v = vs[q], ws = v.t.split(' '), cand = ws.map((w, i) => [i, clean(w)]).filter(([, w]) => w.length >= 4);
      const [idx, word] = cand[Math.floor(Math.random() * cand.length)];
      const opts4 = [word, ...allWords.filter(w => w.toLowerCase() !== word.toLowerCase()).sort(() => Math.random() - .5).slice(0, 3)].sort(() => Math.random() - .5);
      cur = { v, ws, idx, word, opts4 };
    };
    const draw = () => {
      if (q >= vs.length) {
        $('#main').innerHTML = `<div class="page">${back}<h1>Lückentext</h1><div class="card"><b class="ok">${score} von ${vs.length} richtig</b></div><button class="btn full" id="again">Neue Runde</button></div>`;
        bindBack(); $('#again').onclick = () => PAGES.spiele({ g: 'luecke' }); if (score >= 4) Game.win(); return;
      }
      const { v, ws, idx, word, opts4 } = cur;
      const text = ws.map((w, i) => i === idx ? (picked ? `<b class="${picked === word ? 'ok' : 'gold'}">${esc(w)}</b>` : '<span class="gap">_____</span>') : esc(w)).join(' ');
      $('#main').innerHTML = `<div class="page">${back}<h1>Lückentext</h1><p class="sub">Vers ${q + 1} von ${vs.length} · Welches Wort fehlt?</p>
        <div class="card" style="font-family:var(--serif);font-size:1.2em;line-height:1.6">„${text}“<div class="gold" style="font-size:.75em;margin-top:8px;font-family:var(--sans)">${esc(v.r)}</div></div>
        <div class="card">${opts4.map(o => `<button class="list-item ${picked ? (o === word ? 'right' : o === picked ? 'wrong' : '') : ''}" data-o="${esc(o)}" ${picked ? 'disabled' : ''}><div class="grow"><b>${esc(o)}</b></div></button>`).join('')}</div>
        ${picked ? '<button class="btn full" id="nx">Weiter</button>' : ''}</div>`;
      bindBack();
      pickConfirm(document.querySelectorAll('[data-o]'), b => { picked = b.dataset.o; if (picked === word) score++; draw(); });
      const n = $('#nx'); if (n) n.onclick = () => { q++; picked = null; if (q < vs.length) next(); draw(); };
    };
    next(); return draw();
  }
  if (opts.g === 'stimmt') {
    const S = [['Jesus wurde in Nazareth geboren.', false, 'Er wurde in Bethlehem geboren und wuchs in Nazareth auf.', 'Lukas 2'],
      ['Mose führte das Volk Israel durch das Rote Meer.', true, 'Gott teilte das Meer, und Israel ging trockenen Fußes hindurch.', '2. Mose 14'],
      ['Jesus berief zwölf Jünger.', true, 'Er wählte zwölf aus, die bei ihm sein sollten.', 'Markus 3'],
      ['Jona wurde von einem Löwen verschluckt.', false, 'Es war ein großer Fisch.', 'Jona 2'],
      ['David war der erste König Israels.', false, 'Der erste König war Saul.', '1. Samuel 10'],
      ['Bei der Hochzeit in Kana verwandelte Jesus Wasser in Wein.', true, 'Das war sein erstes Zeichen.', 'Johannes 2'],
      ['Petrus verleugnete Jesus zweimal.', false, 'Es war dreimal, bevor der Hahn krähte.', 'Lukas 22'],
      ['Jesus fastete 40 Tage in der Wüste.', true, 'Danach wurde er vom Teufel versucht.', 'Matthäus 4'],
      ['Abraham baute die Arche.', false, 'Die Arche baute Noah.', '1. Mose 6'],
      ['Lazarus war der Bruder von Maria und Marta.', true, 'Jesus weckte ihn in Betanien vom Tod auf.', 'Johannes 11'],
      ['Zachäus war Fischer.', false, 'Er war Oberzöllner in Jericho.', 'Lukas 19'],
      ['Die Offenbarung ist das letzte Buch der Bibel.', true, 'Sie steht ganz am Ende des Neuen Testaments.', 'Offenbarung 1'],
      ['Goliat war ein Philister.', true, 'Er war der Riese aus Gat im Heer der Philister.', '1. Samuel 17'],
      ['Paulus schrieb einen Brief an die Römer.', true, 'Der Römerbrief ist einer seiner bekanntesten Briefe.', 'Römer 1'],
      ['Psalm 23 beginnt mit „Der HERR ist mein Hirte“.', true, 'Der bekannte Hirtenpsalm stammt von David.', 'Psalm 23'],
      ['Die Zehn Gebote empfing Mose auf dem Berg Karmel.', false, 'Er empfing sie auf dem Berg Sinai.', '2. Mose 19']];
    const order = S.map((_, i) => i).sort(() => Math.random() - .5).slice(0, 8); let q = 0, score = 0, ans = null;
    const draw = () => {
      if (q >= order.length) {
        $('#main').innerHTML = `<div class="page">${back}<h1>Stimmt's?</h1><div class="card"><b class="ok">${score} von ${order.length} richtig</b></div><button class="btn full" id="again">Neue Runde</button></div>`;
        bindBack(); $('#again').onclick = () => PAGES.spiele({ g: 'stimmt' }); if (score >= 6) Game.win(); return;
      }
      const [t, val, why, ref] = S[order[q]]; const right = ans !== null && ans === val;
      $('#main').innerHTML = `<div class="page">${back}<h1>Stimmt's?</h1><p class="sub">Aussage ${q + 1} von ${order.length} · ${score} richtig</p>
        <div class="card" style="font-family:var(--serif);font-size:1.25em;line-height:1.5;text-align:center;padding:26px 18px">${esc(t)}</div>
        ${ans === null ? `<div class="row" style="gap:10px"><button class="btn ghost full" data-a="1">✔ Stimmt</button><button class="btn ghost full" data-a="0">✘ Stimmt nicht</button></div>`
          : `<div class="card"><b class="${right ? 'ok' : 'gold'}">${right ? '✔ Richtig!' : '✘ Leider falsch.'}</b> ${val ? 'Das stimmt.' : 'Das stimmt nicht.'} ${esc(why)}</div>
             <button class="btn ghost full" id="read" style="margin-bottom:8px">📖 Nachlesen: ${esc(ref)}</button><button class="btn full" id="nx">Weiter</button>`}</div>`;
      bindBack();
      pickConfirm(document.querySelectorAll('[data-a]'), b => { ans = b.dataset.a === '1'; if (ans === val) score++; draw(); }, document.querySelector('[data-a]')?.parentElement);
      const r = $('#read'); if (r) r.onclick = () => { const p = findPassage(ref); if (p) showPassage(p); };
      const n = $('#nx'); if (n) n.onclick = () => { q++; ans = null; draw(); };
    };
    return draw();
  }
  if (opts.g === 'wortsuche' || opts.g === 'sagte') {
    const X = await load('games_extra');
    if (opts.g === 'wortsuche') {
      const N = 10, pool = (EN_MODE ? X.words.en : X.words.de).filter(w => w.length <= N).sort(() => Math.random() - .5);
      const grid = Array.from({ length: N }, () => Array(N).fill('')), placed = [];
      const dirs = [[0, 1], [1, 0], [1, 1]];
      for (const w of pool) {
        if (placed.length >= 6) break;
        for (let t = 0; t < 80; t++) {
          const [dr, dc] = dirs[Math.floor(Math.random() * 3)], r = Math.floor(Math.random() * (N - dr * (w.length - 1))), c = Math.floor(Math.random() * (N - dc * (w.length - 1)));
          const cells = [...w].map((_, i) => [r + dr * i, c + dc * i]);
          if (cells.every(([rr, cc], i) => !grid[rr][cc] || grid[rr][cc] === w[i])) { cells.forEach(([rr, cc], i) => grid[rr][cc] = w[i]); placed.push({ w, cells, found: false }); break; }
        }
      }
      const AB = EN_MODE ? 'ABCDEFGHIJKLMNOPRSTUWY' : 'ABCDEFGHIKLMNOPRSTUWÄÖÜ';
      for (const row of grid) for (let i = 0; i < N; i++) if (!row[i]) row[i] = AB[Math.floor(Math.random() * AB.length)];
      let first = null;
      const key = (r, c) => r * N + c;
      const draw = () => {
        const done = placed.every(p => p.found), hit = new Set(placed.filter(p => p.found).flatMap(p => p.cells.map(([r, c]) => key(r, c))));
        $('#main').innerHTML = `<div class="page">${back}<h1>${L('Bibel-Wortsuche', 'Bible word search')}</h1>
          <p class="sub">${L('Tippe den ersten und dann den letzten Buchstaben eines Wortes an. Wörter laufen nach rechts, nach unten oder schräg.', 'Tap the first and then the last letter of a word. Words run right, down or diagonally.')}</p>
          <div class="ws-grid" style="--n:${N}">${grid.map((row, r) => row.map((ch, c) => `<button class="ws-cell ${hit.has(key(r, c)) ? 'found' : ''} ${first && first[0] === r && first[1] === c ? 'pick' : ''}" data-r="${r}" data-c="${c}">${ch}</button>`).join('')).join('')}</div>
          <div class="chips" style="flex-wrap:wrap;margin-top:12px">${placed.map(p => `<span class="chip ${p.found ? 'on' : ''}">${p.found ? '✔ ' : ''}${p.w}</span>`).join('')}</div>
          ${done ? `<div class="card" style="margin-top:12px"><b class="ok">✔ ${L('Alle Wörter gefunden!', 'All words found!')}</b></div><button class="btn full" id="again" style="margin-top:10px">${L('Neues Gitter', 'New grid')}</button>` : ''}</div>`;
        bindBack();
        const a = $('#again'); if (a) a.onclick = () => PAGES.spiele({ g: 'wortsuche' });
        document.querySelectorAll('.ws-cell').forEach(b => b.onclick = () => {
          const r = +b.dataset.r, c = +b.dataset.c;
          if (!first) { first = [r, c]; return draw(); }
          const [r0, c0] = first; first = null;
          const p = placed.find(p => !p.found && p.cells[0][0] === r0 && p.cells[0][1] === c0 && p.cells[p.cells.length - 1][0] === r && p.cells[p.cells.length - 1][1] === c);
          if (p) { p.found = true; if (placed.every(q => q.found)) Game.win(2); }
          else { b.classList.add('shake'); }
          draw();
        });
      };
      return draw();
    }
    // Wer sagte das?
    const Q = X.quotes.slice().sort(() => Math.random() - .5).slice(0, 8), people = [...new Set(X.quotes.map(q => EN_MODE ? q.p_en : q.p))];
    let q = 0, score = 0, ans = null, opts4 = [];
    const draw = () => {
      if (q >= Q.length) {
        $('#main').innerHTML = `<div class="page">${back}<h1>${L('Wer sagte das?', 'Who said it?')}</h1><div class="card"><b class="ok">${score} ${L('von', 'of')} ${Q.length} ${L('richtig', 'correct')}</b></div><button class="btn full" id="again">${L('Neue Runde', 'New round')}</button></div>`;
        bindBack(); $('#again').onclick = () => PAGES.spiele({ g: 'sagte' }); if (score >= 6) Game.win(2); return;
      }
      const it = Q[q], right = EN_MODE ? it.p_en : it.p;
      if (ans === null && !opts4.length) opts4 = [right, ...people.filter(p => p !== right).sort(() => Math.random() - .5).slice(0, 3)].sort(() => Math.random() - .5);
      $('#main').innerHTML = `<div class="page">${back}<h1>${L('Wer sagte das?', 'Who said it?')}</h1><p class="sub">${L('Zitat', 'Quote')} ${q + 1} ${L('von', 'of')} ${Q.length} · ${score} ${L('richtig', 'correct')}</p>
        <div class="card" style="font-family:var(--serif);font-size:1.25em;line-height:1.5;text-align:center;padding:26px 18px">${EN_MODE ? '“' : '„'}${esc(EN_MODE ? it.en : it.de)}“</div>
        ${opts4.map((o, i) => `<button class="btn ghost full ${ans !== null ? (o === right ? 'right' : o === ans ? 'wrong' : '') : ''}" style="justify-content:flex-start;margin-top:8px" data-o="${i}" ${ans !== null ? 'disabled' : ''}>${esc(o)}</button>`).join('')}
        ${ans !== null ? `<div class="card" style="margin-top:12px"><b class="${ans === right ? 'ok' : 'gold'}">${ans === right ? '✔ ' + L('Richtig!', 'Correct!') : '✘ ' + L('Es war', 'It was') + ' ' + esc(right) + '.'}</b></div>
          <button class="btn ghost full" id="read" style="margin-bottom:8px">📖 ${L('Nachlesen', 'Read')}: ${esc(EN_MODE ? it.r_en : it.r)}</button><button class="btn full" id="nx">${L('Weiter', 'Next')}</button>` : ''}</div>`;
      bindBack();
      pickConfirm(document.querySelectorAll('[data-o]'), b => { ans = opts4[+b.dataset.o]; if (ans === right) score++; draw(); });
      const r = $('#read'); if (r) r.onclick = () => { const p = findPassage(it.r); if (p) showPassage(p); };
      const n = $('#nx'); if (n) n.onclick = () => { q++; ans = null; opts4 = []; draw(); };
    };
    return draw();
  }
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ Wachsen</button><h1>Spiele</h1><p class="sub">Spielerisch die Bibel kennenlernen – je gewonnenem Spiel 1–2 Senfkörner (je nach Schwierigkeit), bis zu 10 am Tag.</p>
    <div class="card">
      <button class="list-item" data-tab="tier"><span class="gold" style="font-size:1.4em">🪴</span><div class="grow"><b>${L('Senfkorn-Garten', 'Mustard Seed Garden')}</b><small>${L('Säen, Licht einstellen, ernten und verschenken', 'Sow, set the light, harvest and give')}</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="puzzle"><span class="gold" style="font-size:1.4em">🧩</span><div class="grow"><b>Vers-Puzzle</b><small>Setze einen Bibelvers Wort für Wort zusammen</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="books"><span class="gold" style="font-size:1.4em">📚</span><div class="grow"><b>Bücher der Bibel ordnen</b><small>Tippe die Bücher in der richtigen Reihenfolge an</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="memory"><span class="gold" style="font-size:1.4em">🧠</span><div class="grow"><b>Bibel-Memory</b><small>Finde die Paare: Person und was zu ihr gehört</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="wer"><span class="gold" style="font-size:1.4em">🕵️</span><div class="grow"><b>Wer bin ich?</b><small>Errate die biblische Person – mit möglichst wenig Hinweisen</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="luecke"><span class="gold" style="font-size:1.4em">✍️</span><div class="grow"><b>Lückentext</b><small>Welches Wort fehlt im Bibelvers?</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="stimmt"><span class="gold" style="font-size:1.4em">⚖️</span><div class="grow"><b>Stimmt's?</b><small>Richtig oder falsch – mit Bibelstelle zum Nachlesen</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="wortsuche"><span class="gold" style="font-size:1.4em">🔎</span><div class="grow"><b>${L('Bibel-Wortsuche', 'Bible word search')}</b><small>${L('Finde 6 biblische Wörter im Buchstabengitter', 'Find 6 Bible words in the letter grid')}</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="sagte"><span class="gold" style="font-size:1.4em">💬</span><div class="grow"><b>${L('Wer sagte das?', 'Who said it?')}</b><small>${L('Ordne das Bibelwort der richtigen Person zu', 'Match the Bible quote to the right person')}</small></div><span class="chev">›</span></button>
      <button class="list-item" data-g="candle"><span class="gold" style="font-size:1.4em">🕯️</span><div class="grow"><b>Licht der Welt</b><small>Zünde Kerzen an – jede zehnte bringt einen Vers ans Licht</small></div><span class="chev">›</span></button></div></div>`;
  $('#back').onclick = () => go('wachsen');
  document.querySelectorAll('[data-g]').forEach(b => b.onclick = () => PAGES.spiele({ g: b.dataset.g }));
};

// ---------- BELOHNUNGEN ----------
PAGES.belohnungen = async () => {
  await content();
  const lvl = Game.level(), c = k => Game.c(k);
  const badges = [['🔥', '7 Tage am Stück', (Game.d.best || 0) >= 7], ['📖', '10 Kapitel gelesen', c('read') >= 10], ['📚', '100 Kapitel gelesen', c('read') >= 100],
    ['🙏', '20-mal gebetet', c('pray') >= 20], ['✅', '30 Aufgaben', c('task') >= 30], ['🍃', '5-mal Stille Zeit', c('still') >= 5],
    ['❓', '10 Quizze geschafft', c('quiz') >= 10], ['✨', '10 Fragen an die Bibel-KI', c('ai') >= 10], ['🎮', '10 Spiele gewonnen', c('game') >= 10],
    ['✒️', 'Schreiber erreicht', lvl >= 19], ['👑', 'Prophet erreicht', lvl >= 40]];
  const cur = store.get('candle', 'gold');
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ Wachsen</button><h1>Belohnungen</h1><p class="sub">${Game.num()} Senfkörner · Rang ${lvl}</p>
    <h2>Abzeichen</h2><div class="badges">${badges.map(([i, n, ok]) => `<div class="badge ${ok ? 'on' : ''}"><span>${ok ? i : '🔒'}</span><small>${n}</small></div>`).join('')}</div>
    <h2>Kerzen für „Licht der Welt“</h2><div class="badges">${CANDLES.map(([id, n, col, l]) => { const open = lvl >= 2 * l - 1; return `<button class="badge ${open ? 'on' : ''} ${cur === id ? 'sel' : ''}" data-c="${id}" ${open ? '' : 'disabled'}><span style="color:${col}">${open ? '●' : '🔒'}</span><small>${n}${open ? (cur === id ? ' · aktiv' : '') : ' · ab Rang ' + (2 * l - 1)}</small></button>`; }).join('')}</div>
    <p class="fine">Farben, Schriften und Darstellung sind kostenlos – unter Mehr → Darstellung.</p></div>`;
  $('#back').onclick = () => go('wachsen');
  document.querySelectorAll('[data-c]').forEach(b => b.onclick = () => { store.set('candle', b.dataset.c); PAGES.belohnungen(); });
};

// ---------- WALLPAPER ----------
const PAINTINGS = [['photo_bloch_gethsemane', 'Gethsemane', 'Carl Bloch'], ['photo_bloch_bergpredigt', 'Bergpredigt', 'Carl Bloch'], ['photo_bloch_verklaerung', 'Verklärung', 'Raffael'],
  ['photo_bloch_kreuz', 'Am Kreuz', 'Carl Bloch'], ['photo_bloch_grablegung', 'Grablegung', 'Carl Bloch'], ['photo_bloch_auferstehung', 'Auferstehung', 'Murillo'],
  ['photo_hofmann_gethsemane', 'Gethsemane', 'Heinrich Hofmann'], ['photo_cranach_oelberg', 'Ölberg', 'Lucas Cranach'], ['photo_ge_gethsemane', 'Garten Gethsemane', 'Nikolai Ge']];
const GRADIENTS = [['Nacht', '#2A3554', '#0E1220'], ['Gold', '#5A4527', '#211A12'], ['Morgenrot', '#C9774A', '#4A2346'], ['Ozean', '#1F4E6B', '#0C1C28'], ['Salbei', '#3B5A50', '#14201C'], ['Lavendel', '#4A3F6E', '#1B1729'], ['Schwarz & Gold', '#1A1A1A', '#000000'], ['Pergament', '#F3EAD6', '#D8C7A2']];
const PAINT_WEB = {"photo_bloch_gethsemane": "https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Gethsemane_Carl_Bloch.jpg/1280px-Gethsemane_Carl_Bloch.jpg", "photo_bloch_bergpredigt": "https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Bloch-SermonOnTheMount.jpg/1280px-Bloch-SermonOnTheMount.jpg", "photo_bloch_verklaerung": "https://upload.wikimedia.org/wikipedia/commons/thumb/5/5d/Raphael_-_The_Transfiguration_-_Google_Art_Project.jpg/1280px-Raphael_-_The_Transfiguration_-_Google_Art_Project.jpg", "photo_bloch_kreuz": "https://upload.wikimedia.org/wikipedia/commons/1/17/Christ_at_the_Cross_-_Cristo_en_la_Cruz.jpg", "photo_bloch_grablegung": "https://upload.wikimedia.org/wikipedia/commons/9/91/BurialofChrist_CarlBloch.jpg", "photo_bloch_auferstehung": "https://upload.wikimedia.org/wikipedia/commons/thumb/f/f2/Bartolom%C3%A9_Esteban_Murillo_-_Resurrecci%C3%B3n_del_Se%C3%B1or_-_Google_Art_Project.jpg/1280px-Bartolom%C3%A9_Esteban_Murillo_-_Resurrecci%C3%B3n_del_Se%C3%B1or_-_Google_Art_Project.jpg", "photo_hofmann_gethsemane": "https://upload.wikimedia.org/wikipedia/commons/6/68/Christ_in_Gethsemane.jpg", "photo_cranach_oelberg": "https://upload.wikimedia.org/wikipedia/commons/3/37/Lucas_Cranach_d.%C3%84._-_Christus_am_%C3%96lberg_%28Tokyo%29.jpg", "photo_ge_gethsemane": "https://upload.wikimedia.org/wikipedia/commons/thumb/4/43/Nikolaj_Nikolajewitsch_Ge_001.jpg/1280px-Nikolaj_Nikolajewitsch_Ge_001.jpg"};
function loadImg(src) { return new Promise((ok, no) => { const i = new Image(); if (/^https?:/.test(src)) i.crossOrigin = 'anonymous'; i.onload = () => ok(i); i.onerror = no; i.src = src; }); }
// Gemälde: zuerst aus der App, sonst (falls beim Bauen nicht geladen) aus dem Internet
const paintSrc = {};
async function paintingSrc(id) {
  if (paintSrc[id]) return paintSrc[id];
  for (const s of ['data/img/' + id + '.jpg', PAINT_WEB[id]]) { try { await loadImg(s); return paintSrc[id] = s; } catch {} }
  return null;
}
async function renderWallpaper(canvas, bg, verse, withText) {
  const W = canvas.width, H = canvas.height, ctx = canvas.getContext('2d');
  if (bg.type === 'img') {
    const im = await loadImg(bg.src || await paintingSrc(bg.id)); const s = Math.max(W / im.width, H / im.height);
    ctx.drawImage(im, (W - im.width * s) / 2, (H - im.height * s) / 2, im.width * s, im.height * s);
    const g = ctx.createLinearGradient(0, H * .45, 0, H); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,.75)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  } else {
    const g = ctx.createLinearGradient(0, 0, W * .4, H); g.addColorStop(0, bg.a); g.addColorStop(1, bg.b); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
    ctx.globalAlpha = .9; ctx.fillStyle = bg.light ? '#9A6B24' : '#E6BE85'; const cx = W / 2, cy = H * .36, s = Math.min(W, H) * .12;
    ctx.fillRect(cx - s * .09, cy - s, s * .18, s * 2); ctx.fillRect(cx - s * .6, cy - s * .5, s * 1.2, s * .18); ctx.globalAlpha = 1;
  }
  if (!withText) return;
  const light = bg.light, size = Math.round(Math.min(W, H) * .052);
  ctx.fillStyle = light ? '#2A2216' : '#FFFFFF'; ctx.textAlign = 'center'; ctx.font = `${size}px Lora, Georgia, serif`;
  const words = verse.text.split(' '), lines = []; let line = '';
  for (const w of words) { const t = line ? line + ' ' + w : w; if (ctx.measureText(t).width > W * .78) { lines.push(line); line = w; } else line = t; }
  lines.push(line);
  const lh = size * 1.45, y0 = H * (bg.type === 'img' ? .72 : .58) - (lines.length * lh) / 2;
  ctx.shadowColor = 'rgba(0,0,0,.45)'; ctx.shadowBlur = light ? 0 : size * .3;
  lines.forEach((l, i) => ctx.fillText(l, W / 2, y0 + i * lh));
  ctx.font = `${Math.round(size * .6)}px "Segoe UI", Roboto, sans-serif`; ctx.fillStyle = light ? '#9A6B24' : '#E6BE85';
  ctx.fillText(verse.ref, W / 2, y0 + lines.length * lh + size * .4); ctx.shadowBlur = 0;
}
PAGES.wallpaper = async () => {
  const list = [...PAINTINGS.map(([id, n, a]) => ({ type: 'img', id, n, a })), ...GRADIENTS.map(([n, a, b]) => ({ type: 'grad', n, a, b, light: n === 'Pergament' }))];
  $('#main').innerHTML = '<div class="page"><h1>Wallpaper</h1><p class="muted">Gemälde werden geladen …</p></div>';
  const avail = await Promise.all(list.map(async x => x.type !== 'img' || !!(x.src = await paintingSrc(x.id))));
  const items = list.filter((_, i) => avail[i]);
  const missing = list.length - items.length;
  $('#main').innerHTML = `<div class="page"><h1>Wallpaper</h1><p class="sub">Echte Gemälde (gemeinfrei) und Farben – mit Vers des Tages als Hintergrundbild speichern.</p>
    ${missing ? `<p class="fine">${missing} Gemälde konnten nicht geladen werden – mit Internet erneut öffnen.</p>` : ''}<div class="wp-grid">${items.map((x, i) => `<button class="wp" data-w="${i}" style="${x.type === 'img' ? `background-image:url('${x.src}')` : `background:linear-gradient(160deg,${x.a},${x.b})`}"><span>${esc(x.n)}${x.a && x.type === 'img' ? `<small>${esc(x.a)}</small>` : ''}</span></button>`).join('')}</div></div>`;
  document.querySelectorAll('[data-w]').forEach(b => b.onclick = () => wallpaperEditor(items[+b.dataset.w]));
};
async function wallpaperEditor(bg) {
  const phone = !DESK; let off = 0, withText = true;
  sheet(`<h1 style="margin-top:0">${esc(bg.n)}</h1><p class="sub">${bg.type === 'img' ? esc(bg.a) + (EN_MODE ? ' · public domain (Wikimedia Commons)' : ' · gemeinfrei (Wikimedia Commons)') : 'Farbverlauf'}</p>
    <div style="text-align:center"><canvas id="wpc" width="${phone ? 1080 : 1920}" height="${phone ? 2340 : 1080}" style="width:${phone ? '62%' : '100%'};border-radius:18px;box-shadow:0 10px 30px rgba(0,0,0,.4)"></canvas></div>
    <div class="row" style="margin-top:14px;flex-wrap:wrap"><button class="btn ghost small" id="wpNext">Anderer Vers</button><button class="btn ghost small" id="wpTxt">Vers aus/an</button>
    <button class="btn ghost small" id="wpFmt">${phone ? 'Für PC (quer)' : 'Fürs Handy (hoch)'}</button></div>
    <button class="btn full" style="margin-top:12px" id="wpSave">Als Bild speichern</button>`);
  const c = $('#wpc');
  let drawNo = 0;
  const draw = async () => {
    const no = ++drawNo; c.style.opacity = .45;
    try { await renderWallpaper(c, bg, await dailyVerse(off), withText); if (no === drawNo) c.style.opacity = 1; const m = $('#wpMsg'); if (m) m.remove(); $('#wpSave').disabled = false; }
    catch (e) {
      // kein Internet oder Bild nicht erreichbar: klar sagen und neu versuchen lassen
      if (no !== drawNo || !$('#wpc')) return; $('#wpSave').disabled = true;
      if (!$('#wpMsg')) c.parentElement.insertAdjacentHTML('afterend', `<p class="card" id="wpMsg" style="margin-top:12px">${EN_MODE ? 'This painting could not be loaded. Please check your internet connection.' : 'Das Gemälde konnte nicht geladen werden. Bitte prüfe deine Internetverbindung.'}<br><button class="btn small" id="wpTry" style="margin-top:10px">${EN_MODE ? 'Try again' : 'Nochmal versuchen'}</button></p>`), $('#wpTry').onclick = draw;
    }
  };
  await draw();
  $('#wpNext').onclick = () => { off++; draw(); };
  $('#wpTxt').onclick = () => { withText = !withText; draw(); };
  $('#wpFmt').onclick = () => { const p = c.width < c.height; c.width = p ? 1920 : 1080; c.height = p ? 1080 : 2340; c.style.width = p ? '100%' : '62%'; draw(); };
  $('#wpSave').onclick = async () => {
    const name = 'Jesus-Wallpaper-' + bg.n.replace(/[^A-Za-zÄÖÜäöü]+/g, '-') + '.png', data = c.toDataURL('image/png');
    const FS = window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.Filesystem;
    if (FS) {
      try { await FS.writeFile({ path: name, data: data.split(',')[1], directory: 'DOCUMENTS', recursive: true }); toast('Gespeichert in „Dokumente“: ' + name); return; }
      catch (e) { try { await FS.writeFile({ path: 'Download/' + name, data: data.split(',')[1], directory: 'EXTERNAL_STORAGE', recursive: true }); toast('Gespeichert in „Download“'); return; } catch {} }
    }
    const a = document.createElement('a'); a.href = data; a.download = name; document.body.appendChild(a); a.click(); a.remove(); toast('Bild gespeichert');
  };
}

// ---------- HEUTE: Fortschritt ergänzen ----------
const _heute = PAGES.heute;
PAGES.heute = async () => {
  await _heute(); await content();
  const done = (Game.d.done[Game.today()] || []).length, lvl = Game.level(), r = CONTENT.ranks[lvl - 1];
  const box = document.createElement('div'); box.className = 'card'; box.style.marginTop = '12px'; box.style.cursor = 'pointer';
  box.innerHTML = `<div class="row" style="justify-content:space-between"><div><div class="eyebrow">Näher zu Jesus finden</div><b style="font-size:1.05em">${esc(r.n)} · ${Game.num()} Senfkörner</b><div class="muted" style="font-size:.82em">${done}/3 Aufgaben heute erledigt</div></div><span style="font-size:1.4em">🔥 ${Game.streakNow()}</span></div>`;
  box.onclick = () => go('wachsen');
  const ki = $('#kiCard'); if (ki) ki.after(box);
};

// ---------- MEHR: Darstellung (Schriften), Sprüche, Wallpaper ----------
const _mehr = PAGES.mehr;
PAGES.mehr = async () => {
  await _mehr();
  const h = [...document.querySelectorAll('#main h2')].find(x => x.textContent === 'Farbthema' || x.textContent === 'Color theme');
  if (!h) return;
  const links = document.createElement('div');
  links.innerHTML = `<h2>Inhalte</h2><div class="card">
    <button class="list-item" data-tab="sprueche"><span class="gold">❝</span><div class="grow"><b>Sprüche</b><small>Über 500 Zitate und Bibelverse mit Quelle</small></div><span class="chev">›</span></button>
    <button class="list-item" data-tab="wallpaper"><span class="gold">🖼</span><div class="grow"><b>Wallpaper</b><small>Echte Gemälde und Farben mit Vers</small></div><span class="chev">›</span></button>
    <button class="list-item" id="toRewards"><span class="gold">🏅</span><div class="grow"><b>Belohnungen</b><small>Abzeichen und Kerzenfarben</small></div><span class="chev">›</span></button></div>`;
  const first = document.querySelector('#main h2'); first.before(links);
  $('#toRewards').onclick = () => go('belohnungen');
  const fontsBox = document.createElement('div');
  const opt = (key, cur) => Object.entries(FONTS).map(([k, f]) => `<button class="list-item font-opt" data-${key}="${k}"><span class="grow" style="font-family:${f.css.replace(/"/g, '&quot;')};font-size:${1.05 * (f.boost || 1)}em">${f.n}</span>${cur === k ? '<span class="gold">✓</span>' : ''}</button>`).join('');
  fontsBox.innerHTML = `<h2>Schrift der Bibel</h2><div class="card scroll-box">${opt('bf', S.bibleFont)}</div>
    <h2>Schriftart der App (${Object.keys(FONTS).length})</h2><div class="card scroll-box">${opt('af', S.font)}</div>`;
  h.before(fontsBox);
  document.querySelectorAll('[data-af]').forEach(b => b.onclick = () => { S.font = b.dataset.af; store.set('font', S.font); applyLook(); PAGES.mehr(); });
  document.querySelectorAll('[data-bf]').forEach(b => b.onclick = () => { S.bibleFont = b.dataset.bf; store.set('bibleFont', S.bibleFont); applyLook(); PAGES.mehr(); });
};


// ---------- MINI-WIDGET je nach Seite (PC/Mac) ----------
const W_SIZE = { heute: [400, 440], bibel: [400, 540], kalender: [360, 470], beten: [360, 480], wachsen: [400, 560] };
document.addEventListener('click', e => {
  if (e.target.closest('#titlebar [data-win="widget"]')) store.set('wkind', tab);
  if (e.target.closest('#toWidget')) store.set('wkind', 'heute');
}, true);
const wFull = (t, o) => { DESK.win('full'); setTimeout(() => go(t, o), 250); };
// Stecknadel im kleinen Fenster: zeigt klar, ob es immer vorne bleibt
const wPin = on => `<button data-w="pin" class="w-pin ${on ? 'on' : ''}" aria-pressed="${!!on}" title="${on ? L('Bleibt immer vorne. Antippen zum Lösen', 'Always stays in front. Click to release') : L('Anheften: Fenster bleibt immer im Vordergrund', 'Pin: window always stays in front')}">📌 ${on ? L('Vorne', 'On top') : L('Anheften', 'Pin')}</button>`;
// Seiten ohne eigene Kleinansicht (Spiele, Quiz, Töne …) laufen im kleinen Fenster einfach weiter
const wLive = k => !W_SIZE[k] && k !== 'vers';
renderWidget = async function (offset = 0) {
  const kind = store.get('wkind', 'heute'), W = $('#widget');
  const live = wLive(kind), top0 = (await DESK.state()).top; document.documentElement.classList.toggle('live', live);
  const sz = W_SIZE[kind] || (live ? [420, 640] : [380, 230]); if (DESK && DESK.size) DESK.size(sz[0], sz[1]);
  const titles = { heute: '✝ Heute', bibel: '📖 Bibel', kalender: '📅 Kalender', beten: '🙏 Beten', wachsen: '🌱 Näher zu Jesus', vers: '✝ Vers des Tages' };
  const head = `<div class="w-top"><span class="eyebrow">${titles[kind] || (live ? '✝ Jesus' : titles.vers)}</span>
    <div class="w-btns">${kind === 'vers' ? '<button data-w="next" title="Nächster Vers">↻</button>' : ''}${wPin(top0)}<button data-w="full" class="w-big" title="Zurück zur ganzen App (Esc)">⤢ Groß</button><button data-w="close" title="Schließen">✕</button></div></div>`;
  let body = '';
  if (live) { W.innerHTML = head; if (tab !== kind) go(kind); }
  else if (kind === 'heute') {
    const now = new Date(), h = now.getHours();
    const [v, prayers] = await Promise.all([dailyVerse(), load('prayers')]);
    const cat = h < 11 ? 'morgen' : h < 15 ? 'mittag' : 'abend', pl = prayers.filter(p => p.cat === cat), p = pl[dayIndex() % pl.length], f = nextFeast();
    body = `<div class="w-date">${now.toLocaleDateString(LOCALE(), { weekday: 'long', day: 'numeric', month: 'long' })}</div>
      <div class="w-text" style="flex:none">${esc(v.text)}</div><div class="w-ref">${esc(v.ref)}</div>
      <div class="w-row"><div class="w-box"><small>Nächstes Fest</small><b>${esc(f.name)}</b><br>${f.text}</div>
      <button class="w-box" id="wPray"><small>Gebet für jetzt</small><b>${esc(p.t_de)}</b></button></div>
      <form class="w-ask" id="wAsk"><input id="wQ" placeholder="Frag die Bibel-KI …"><button>➤</button></form>`;
    W.innerHTML = head + `<div class="w-body">${body}</div>`;
    $('#wPray').onclick = () => { DESK.win('full'); setTimeout(() => { go('beten'); showPrayer(p); }, 250); };
    $('#wAsk').onsubmit = e => { e.preventDefault(); const q = $('#wQ').value.trim(); if (q) wFull('ki', { ask: q }); };
  } else if (kind === 'bibel') {
    const { b, c } = S.pos, books = await bible(S.tr), ch = (books[b - 1] || [])[c - 1] || [];
    body = `<div class="w-nav"><button id="wPrev">‹</button><b>${BOOKS[b - 1]} ${c}</b><button id="wNext">›</button></div>
      <div class="w-verses">${ch.map((t, i) => `<p style="margin:0 0 6px"><sup>${verseNo(S.tr, b, c, i + 1)}</sup>${esc(cleanBibleText(t))}</p>`).join('')}</div>`;
    W.innerHTML = head + `<div class="w-body">${body}</div>`;
    const move = d => { let nb = b, nc = c + d; if (nc < 1) { nb = Math.max(1, b - 1); nc = (books[nb - 1] || []).length || 1; } else if (nc > (books[b - 1] || []).length) { nb = Math.min(66, b + 1); nc = 1; } S.pos = { b: nb, c: nc }; store.set('pos', S.pos); renderWidget(); };
    $('#wPrev').onclick = () => move(-1); $('#wNext').onclick = () => move(1);
  } else if (kind === 'kalender') {
    await content();
    const st = renderWidget.cal || (renderWidget.cal = { sel: new Date() }), today = new Date(), y = today.getFullYear(), m = today.getMonth();
    const first = new Date(y, m, 1), pad = (first.getDay() + 6) % 7, days = new Date(y, m + 1, 0).getDate();
    let cells = (EN_MODE ? ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'] : ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So']).map(d => `<span class="h">${d}</span>`).join('') + '<span></span>'.repeat(pad);
    for (let d = 1; d <= days; d++) { const dt = new Date(y, m, d); cells += `<span data-d="${d}" style="cursor:pointer" class="${sameDay(dt, today) ? 't' : ''} ${eventsOn(dt).length ? 'e' : ''} ${sameDay(dt, st.sel) && !sameDay(dt, today) ? 'gold' : ''}">${d}</span>`; }
    const evs = eventsOn(st.sel), [sn] = season(st.sel);
    body = `<div class="w-nav"><b>${first.toLocaleDateString(LOCALE(), { month: 'long', year: 'numeric' })}</b><span class="muted" style="font-size:.75em">${sn}</span></div>
      <div class="w-cal">${cells}</div>
      <div class="w-date" style="margin-top:4px">${st.sel.toLocaleDateString(LOCALE(), { weekday: 'long', day: 'numeric', month: 'long' })}</div>
      ${evs.length ? evs.map(ev => { const dt = eventDetail(ev); return `<div class="w-box"><small>${ev.kind === 'antiphon' ? 'Adventsruf' : ev.kind === 'gedenk' ? 'Gedenktag' : ev.kind === 'history' ? 'Kirchengeschichte' : 'Fest'}</small><b>${esc(ev.t)}</b><br>${esc((dt && dt.story ? dt.story : ev.info).slice(0, 160))}${(dt && dt.story || ev.info).length > 160 ? '…' : ''}</div>`; }).join('') : '<div class="w-box">Kein besonderer Tag – ein ganz normaler Tag mit Gott.</div>'}`;
    W.innerHTML = head + `<div class="w-body">${body}</div>`;
    W.querySelectorAll('[data-d]').forEach(x => x.onclick = () => { st.sel = new Date(y, m, +x.dataset.d); renderWidget(); });
  } else if (kind === 'beten') {
    const prayers = await load('prayers'), st = renderWidget.pray || (renderWidget.pray = { p: null });
    if (st.p) {
      const p = st.p;
      body = `<div class="w-nav"><button id="wBack">‹</button><b>${esc(p.t_de)}</b></div><div class="w-verses" style="white-space:pre-wrap">${esc(p.de)}</div>${findPassage(p.s_de) ? `<button class="w-opt" id="wSrc" style="text-align:left">📖 ${esc(p.s_de)} ›</button>` : `<div class="w-date">📖 ${esc(p.s_de)}</div>`}
        ${holdButton('wAmen', EN_MODE ? 'Press and hold: Amen 🙏' : 'Gedrückt halten: Amen 🙏', () => { Game.award(5, 'pray.' + p.id + '.' + Game.today(), 'pray'); st.p = null; renderWidget(); })}`;
      W.innerHTML = head + `<div class="w-body">${body}</div>`;
      $('#wBack').onclick = () => { st.p = null; renderWidget(); };
      const ws = $('#wSrc'); if (ws) ws.onclick = () => { DESK.win('full'); setTimeout(() => showPassage(findPassage(p.s_de)), 300); };
      if (Game.prayersFull() && !Game.d.once['pray.' + p.id + '.' + Game.today()]) { $('#wAmen').disabled = true; $('#wAmen').textContent = `${Game.PRAYER_LIMIT} / ${Game.PRAYER_LIMIT} ${EN_MODE ? 'prayers today' : 'Gebete heute'}`; }
    } else {
      const order = ['vaterunser', 'credo', 'luther_morgen', 'luther_abend', 'franziskus', 'gloria'];
      const h = new Date().getHours(), cat = h < 11 ? 'morgen' : h < 15 ? 'mittag' : 'abend';
      const list = [...order.map(id => prayers.find(p => p.id === id)).filter(Boolean), ...prayers.filter(p => p.cat === cat).slice(0, 6), ...prayers.filter(p => ['sorgen', 'kraft', 'dank'].includes(p.cat)).slice(0, 6)];
      const seen = new Set(), uniq = list.filter(p => !seen.has(p.id) && seen.add(p.id));
      body = uniq.map((p, i) => `<button class="w-item" data-p="${i}"><b>${esc(p.t_de)}</b><small>${esc((CATS[p.cat] || [''])[0])}</small></button>`).join('');
      W.innerHTML = head + `<div class="w-body">${body}</div>`;
      W.querySelectorAll('[data-p]').forEach(x => x.onclick = () => { st.p = uniq[+x.dataset.p]; renderWidget(); });
    }
  } else if (kind === 'wachsen') {
    await content();
    const lvl = Game.level(), ranks = CONTENT.ranks, r = ranks[lvl - 1], nx = ranks[lvl];
    const prog = nx ? Math.min(1, Math.max(0, (Game.d.xp - r.xp) / (nx.xp - r.xp))) : 1, done = Game.d.done[Game.today()] || [], tasks = tasksToday();
    const qz = renderWidget.qz || (renderWidget.qz = { i: dayIndex() * 7 % CONTENT.quiz.length, a: null }), q = CONTENT.quiz[qz.i % CONTENT.quiz.length];
    body = `<div class="w-box"><small>Rang ${lvl} von ${RANKS().length}</small><b style="font-family:var(--serif);font-size:1.25em">${esc(r.n)}</b> <span class="muted">· 🔥 ${Game.streakNow()}</span>
        <div class="w-bar" style="margin:6px 0 3px"><i style="width:${Math.round(prog * 100)}%"></i></div><span class="muted">🌱 ${Game.num()} Senfkörner${nx ? ` · noch ${Game.num(nx.xp - Game.d.xp)} bis ${esc(nx.n)}` : ''}</span></div>
      <div class="w-date">Aufgaben für heute (${done.length}/3)</div>
      ${tasks.map((t, i) => `<button class="w-item" data-t="${i}">${done.includes(t.id) ? '✅' : '⭕'} <b>${esc(t.t)}</b><small>${esc(t.s)}</small></button>`).join('')}
      <div class="w-date">Quizfrage</div>
      <div class="w-box"><b>${esc(q.q)}</b>${q.o.map((o, i) => `<button class="w-opt ${qz.a !== null ? (i === q.c ? 'right' : i === qz.a ? 'wrong' : '') : ''}" data-o="${i}" ${qz.a !== null ? 'disabled' : ''}>${esc(o)}</button>`).join('')}
        ${qz.a !== null ? `<div style="margin-top:6px">${qz.a === q.c ? '✔ Richtig!' : '✘ Leider falsch.'} <span class="muted">${esc(q.w || '')}</span></div><button class="w-opt" id="wNextQ" style="text-align:center">Nächste Frage</button>` : ''}</div>`;
    W.innerHTML = head + `<div class="w-body">${body}</div>`;
    W.querySelectorAll('[data-t]').forEach(x => x.onclick = () => { const t = tasks[+x.dataset.t]; DESK.win('full'); setTimeout(() => { go('wachsen'); openTask(t); }, 250); });
    pickConfirm(W.querySelectorAll('[data-o]'), x => { qz.a = +x.dataset.o; Game.award(qz.a === q.c ? 1 : -1, 'wquiz.' + qz.i + '.' + Game.today(), qz.a === q.c ? 'quiz' : null); renderWidget(); });
    const nq = $('#wNextQ'); if (nq) nq.onclick = () => { qz.i++; qz.a = null; renderWidget(); };
  } else {
    const v = await dailyVerse(offset), f = nextFeast();
    W.innerHTML = head + `<div class="w-text">${esc(v.text)}</div><div class="w-ref">${esc(v.ref)}</div><div class="w-feast">${esc(f.name)} ${f.text}</div>`;
  }
  W.querySelectorAll('[data-w]').forEach(b => b.onclick = () => {
    if (b.dataset.w === 'next') renderWidget(offset + 1); else if (b.dataset.w === 'full') DESK.win('full'); else DESK.win('close');
  });
  const bindPin = () => { const x = W.querySelector('[data-w="pin"]'); if (x) x.onclick = () => { DESK.win('pin'); setTimeout(async () => { x.outerHTML = wPin((await DESK.state()).top); bindPin(); syncTitlebar(); }, 120); }; }; bindPin();
  const top = W.querySelector('.w-top'); if (top) top.ondblclick = () => DESK.win('full');
};
