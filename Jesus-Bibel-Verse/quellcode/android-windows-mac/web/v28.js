/* v2.8: große Sprüche-Sammlung, großes Quiz, Wallpaper-Studio, Widgets, App-Symbole */
'use strict';
const enc = o => JSON.stringify(o).replace(/'/g, '&#39;');
const NATIVE = () => window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.JesusWidgets;

// ---------- Farben: gleicher Stand auf allen Geräten ----------
(function () {
  const m = { oliv: ['#C8D48E', 'Ölberg', 'Olive'], bordeaux: ['#E79AAE', 'Bordeaux', 'Bordeaux'], schiefer: ['#B6C2DA', 'Schiefer', 'Slate'], weinrot: ['#D98A9A', 'Weinrot', 'Wine red'] };
  for (const [k, [c, d, e]] of Object.entries(m)) if (!ACCENTS[k]) { ACCENTS[k] = c; ACCENT_NAMES[k] = L(d, e); }
  THEMES.dank = L('Dank & Lob', 'Thanks & praise'); THEMES.weisheit = L('Weisheit', 'Wisdom'); THEMES.frieden = L('Frieden', 'Peace');
})();

// ---------- SPRÜCHE ----------
const favs = { list: () => store.get('favSayings', []), has: id => favs.list().includes(id), toggle(id) { const l = favs.list(), i = l.indexOf(id); if (i >= 0) l.splice(i, 1); else l.unshift(id); store.set('favSayings', l); syncWidgets(); return i < 0; } };
const sayRef = s => s.r ? { b: s.r[0], c: s.r[1], v: EN_MODE ? s.r[3] : s.r[2] } : null;
const quoteText = s => (EN_MODE ? '“' : '„') + s.de + (EN_MODE ? '”' : '“');
async function copyText(t) { try { await navigator.clipboard.writeText(t); } catch { const a = document.createElement('textarea'); a.value = t; document.body.appendChild(a); a.select(); document.execCommand('copy'); a.remove(); } }
PAGES.sprueche = async (opts = {}) => {
  const all = await load('sayings'), th = opts.theme || 'alle';
  const card = s => { const r = sayRef(s), f = favs.has(s.id); return `<div class="card saying"><div class="say-t">${esc(quoteText(s))}</div>
    <div class="row say-row">${r ? `<button class="src-link read-btn" data-ref='${enc(r)}'>📖 ${esc(s.src)} ›</button>` : `<span class="muted say-src">— ${esc(s.src)}</span>`}
    <span class="say-act"><button class="ico-btn ${f ? 'on' : ''}" data-fav="${s.id}" aria-label="${L('Merken', 'Save')}" title="${L('Merken', 'Save')}">${f ? '♥' : '♡'}</button><button class="ico-btn" data-copy="${s.id}" aria-label="${L('Kopieren', 'Copy')}" title="${L('Kopieren', 'Copy')}">⧉</button><button class="ico-btn" data-img="${s.id}" aria-label="${L('Als Bild gestalten', 'Design as picture')}" title="${L('Als Bild gestalten', 'Design as picture')}">🖼</button></span></div></div>`; };
  const n = k => k === 'alle' ? all.length : k === 'fav' ? favs.list().length : all.filter(s => s.theme === k).length;
  $('#main').innerHTML = `<div class="page"><h1>${L('Sprüche', 'Quotes')}</h1><p class="sub">${L(`${all.length} echte Zitate und Bibelverse – immer mit Quelle`, `${all.length} real quotes and Bible verses – always with a source`)}</p>
    <input id="sq" class="field" placeholder="${L('Spruch, Wort oder Quelle suchen …', 'Search quote, word or source …')}" value="${esc(opts.q || '')}">
    <div class="chips" style="margin-top:12px">${[['alle', L('Alle', 'All')], ['fav', '♥ ' + L('Favoriten', 'Favorites')], ...Object.entries(THEMES)].map(([k, t]) => `<button class="chip ${th === k ? 'on' : ''}" data-th="${k}">${t} <small>${n(k)}</small></button>`).join('')}</div>
    <div id="sayList" style="margin-top:14px"></div><div id="sayMore"></div></div>`;
  let list = [], shown = 0;
  const more = () => { const part = list.slice(shown, shown + 40); shown += part.length; $('#sayList').insertAdjacentHTML('beforeend', part.map(card).join('')); $('#sayMore').innerHTML = shown < list.length ? `<button class="btn ghost full" id="sayBtn">${L(`Weitere ${list.length - shown} Sprüche`, `${list.length - shown} more quotes`)}</button>` : ''; const b = $('#sayBtn'); if (b) b.onclick = more; };
  const run = () => {
    const w = fold($('#sq').value.trim()).split(/\s+/).filter(Boolean);
    list = th === 'fav' ? favs.list().map(id => all.find(s => s.id === id)).filter(Boolean) : th === 'alle' ? all : all.filter(s => s.theme === th);
    if (w.length) list = list.filter(s => { const f = fold(s.de + ' ' + s.src); return w.every(x => f.includes(x)); });
    shown = 0; $('#sayList').innerHTML = list.length ? '' : `<div class="card muted">${th === 'fav' && !w.length ? L('Noch keine Favoriten. Tippe bei einem Spruch auf das Herz.', 'No favorites yet. Tap the heart on a quote.') : L('Nichts gefunden – versuch ein anderes Wort.', 'Nothing found – try another word.')}</div>`; more();
  };
  $('#sq').oninput = () => { clearTimeout(run.t); run.t = setTimeout(run, 160); };
  document.querySelectorAll('[data-th]').forEach(x => x.onclick = () => PAGES.sprueche({ theme: x.dataset.th, q: $('#sq').value }));
  $('#sayList').onclick = async e => {
    const b = e.target.closest('button'); if (!b) return; const s = id => all.find(x => x.id === id);
    if (b.dataset.fav) { const on = favs.toggle(b.dataset.fav); b.textContent = on ? '♥' : '♡'; b.classList.toggle('on', on); toast(on ? L('Gemerkt ♥', 'Saved ♥') : L('Entfernt', 'Removed')); }
    else if (b.dataset.copy) { const x = s(b.dataset.copy); await copyText(quoteText(x) + ' – ' + x.src); toast(L('Kopiert', 'Copied')); b.textContent = '✓'; setTimeout(() => { b.textContent = '⧉'; }, 1500); }
    else if (b.dataset.img) { const x = s(b.dataset.img); go('studio', { text: x.de, ref: x.src }); }
  };
  run();
};

// ---------- BIBEL-QUIZ (alles außer den Propheten – die haben ihr eigenes, größtes Quiz) ----------
const QUIZ_SETS = { leicht: [L('Bibel-Grundwissen', 'Bible basics'), 'daily_quiz', '🌱', '#9CC5A1'], schwer: [L('Für Bibelkenner – schwer', 'For experts – hard'), 'quiz_hard', '🔥', '#F0A070'], mix: [L('Alles gemischt', 'Everything mixed'), null, '🎲', '#B8A8F0'] };
async function quizPool(k) {
  const one = async f => (await load(f)).filter(q => !q.p).map(q => ({ key: f[0] + q.id, q: EN_MODE ? q.q_en : q.q, o: EN_MODE ? q.o_en : q.o, w: EN_MODE ? q.r_en : q.r }));
  return QUIZ_SETS[k][1] ? one(QUIZ_SETS[k][1]) : (await Promise.all(['daily_quiz', 'quiz_hard'].map(one))).flat();
}
const shuf = a => { a = a.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
PAGES.quizwahl = async () => {
  const st = store.get('bigquiz', {}), cards = [];
  for (const [k, [n, , ic, col]] of Object.entries(QUIZ_SETS)) { const pool = await quizPool(k), known = pool.filter(q => st[q.key]).length; cards.push(`<button class="tile" style="--tint:${col}" data-qs="${k}"><span class="dot">${ic}</span><div><b>${n}</b><br><small>${L(`${pool.length} Fragen · ${known} schon gewusst`, `${pool.length} questions · ${known} known`)}</small><div class="bar" style="margin:8px 0 0"><i style="width:${Math.round(known / pool.length * 100)}%"></i></div></div></button>`); }
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ ${L('Wachsen', 'Grow')}</button><h1>${L('Bibel-Quiz', 'Bible quiz')}</h1>
    <p class="sub">${L('Fragen quer durch die ganze Bibel – mit Bibelstelle zum Nachlesen. Fragen, die du noch nicht wusstest, kommen zuerst.', 'Questions from the whole Bible – each with a Bible passage to look up. Questions you have not known yet come first.')}</p>
    <div class="grid2">${cards.join('')}</div>
    <p class="fine">${L('10 Fragen pro Runde · 1 Senfkorn je richtige Antwort, höchstens 20 am Tag', '10 questions per round · 1 seed per right answer, 20 a day at most')}</p></div>`;
  $('#back').onclick = () => go('wachsen');
  document.querySelectorAll('[data-qs]').forEach(b => b.onclick = () => bigQuiz(b.dataset.qs));
};
async function bigQuiz(k) {
  const pool = await quizPool(k), st = store.get('bigquiz', {});
  const qs = [...shuf(pool.filter(q => !st[q.key])), ...shuf(pool.filter(q => st[q.key]))].slice(0, 10).map(q => { const right = q.o[0], o = shuf(q.o); return { ...q, o, c: o.indexOf(right) }; });
  let i = 0, ok = 0;
  const step = () => {
    if (i >= qs.length) {
      const t = Game.today(), keys = Object.keys(Game.d.once).filter(x => x.startsWith('bigq.' + t + '.')), had = keys.reduce((a, x) => a + (+x.split('.').pop() || 0), 0), pts = Math.min(ok, 20 - had);
      if (pts > 0) Game.award(pts, 'bigq.' + t + '.' + (keys.length + 1) + '.' + pts, 'quiz');
      $('#main').innerHTML = `<div class="page" style="text-align:center"><div style="font-size:3em;margin-top:30px">${ok >= 9 ? '🏆' : ok >= 6 ? '🌟' : '🌱'}</div><h1>${L(`${ok} von ${qs.length} richtig`, `${ok} of ${qs.length} correct`)}</h1>
        <p class="sub">${ok >= 9 ? L('Stark! Du kennst deine Bibel.', 'Great! You know your Bible.') : ok >= 6 ? L('Gut gemacht – weiter so.', 'Well done – keep going.') : L('Jede Frage bringt dich weiter. Lies die Stellen in Ruhe nach.', 'Every question helps you grow. Take your time to read the passages.')}</p>
        <button class="btn full" id="again">${L('Nächste Runde', 'Next round')}</button><button class="btn ghost full" style="margin-top:10px" id="back">${L('Zurück zur Auswahl', 'Back to selection')}</button></div>`;
      $('#again').onclick = () => bigQuiz(k); $('#back').onclick = () => PAGES.quizwahl(); return;
    }
    const q = qs[i];
    $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ ${L('Bibel-Quiz', 'Bible quiz')}</button><div class="row" style="justify-content:space-between;margin-top:12px"><span class="eyebrow">${QUIZ_SETS[k][0]} · ${i + 1}/${qs.length}</span><b class="gold">${ok} ✓</b></div>
      <div class="bar" style="margin:8px 0 16px"><i style="width:${i / qs.length * 100}%"></i></div>
      <div class="card"><div style="font-size:1.25em;font-weight:600;margin:4px 0 16px">${esc(q.q)}</div>${q.o.map((o, n) => `<button class="btn ghost full" style="justify-content:flex-start;text-align:left;margin-top:8px" data-a="${n}">${esc(o)}</button>`).join('')}<div id="qa"></div></div></div>`;
    $('#back').onclick = () => PAGES.quizwahl();
    document.querySelectorAll('[data-a]').forEach(b => b.onclick = () => {
      const a = +b.dataset.a, right = a === q.c; if (right) ok++;
      document.querySelectorAll('[data-a]').forEach(x => { x.disabled = true; const n = +x.dataset.a; if (n === q.c) x.classList.add('right'); else if (n === a) x.classList.add('wrong'); });
      const s = store.get('bigquiz', {}); if (right) s[q.key] = 1; else delete s[q.key]; store.set('bigquiz', s);
      $('#qa').innerHTML = `<p style="margin:16px 0 0;font-weight:700" class="${right ? 'ok' : 'no'}">${right ? L('Richtig!', 'Correct!') : L('Leider falsch.', 'Not quite.')}</p>${readButton(q.w)}<button class="btn full" style="margin-top:10px" id="qn">${i + 1 < qs.length ? L('Weiter', 'Next') : L('Auswerten', 'See result')}</button>`;
      $('#qn').onclick = () => { i++; step(); }; $('#qn').scrollIntoView({ block: 'nearest', behavior: 'smooth' });
    });
  };
  step();
}
const _wachsen28 = PAGES.wachsen;
PAGES.wachsen = async (...a) => {
  await _wachsen28(...a); const g = $('#gamesBtn'); if (!g || $('#bigQ')) return;
  const n = (await quizPool('mix')).length, b = document.createElement('button'); b.className = 'tile'; b.id = 'bigQ'; b.style.setProperty('--tint', '#F0A070');
  b.innerHTML = `<span class="dot">🔥</span><div><b>${L('Bibel-Quiz', 'Bible quiz')}</b><br><small>${L(`${n} Fragen – leicht bis schwer`, `${n} questions – easy to hard`)}</small></div>`;
  b.onclick = () => go('quizwahl'); g.before(b); syncWidgets();
};

// ---------- WALLPAPER-STUDIO ----------
const FMT = { phone: [1080, 2340, L('Handy', 'Phone')], pc: [1920, 1080, 'PC'], story: [1080, 1920, 'Story 9:16'], post: [1080, 1350, 'Post 4:5'], square: [1080, 1080, L('Quadrat', 'Square')] };
const ST_GRADS = [['#2A3554', '#0E1220'], ['#5A4527', '#211A12'], ['#C9774A', '#4A2346'], ['#1F4E6B', '#0C1C28'], ['#3B5A50', '#14201C'], ['#4A3F6E', '#1B1729'], ['#1A1A1A', '#000000'], ['#F3EAD6', '#D8C7A2'], ['#FFFFFF', '#ECECF1'], ['#FBE3E8', '#E8B9C6'], ['#DCEBF8', '#A9CBE8'], ['#E4EFE0', '#A9C6A2'],
  ['#F7C978', '#D9654B'], ['#7F5AF0', '#2B1055'], ['#0F9B8E', '#0A2A43'], ['#F0617E', '#5B1F4B'], ['#8E9BB3', '#3A4254'], ['#C8A46A', '#6B4A22'], ['#FFD9A0', '#F08A8A'], ['#0B3D2E', '#041712'], ['#6E1E2E', '#22070D'], ['#B7C7D9', '#6F86A3'], ['#EFE6FA', '#C9B8EE'], ['#33363B', '#141517']];
const ST_COL = ['#FFFFFF', '#F6D49C', '#E6BE85', '#D4AF37', '#1E1E22', '#5A4527', '#F2C3CF', '#F0617E', '#9FD6F2', '#1F4E6B', '#BFDCCB', '#2E6B4F', '#D6CBF3', '#5F4BA6', '#FFAE98', '#7A2238'];
const ST_EMO = '✝️ 🕊️ 🙏 ❤️ ❤️‍🔥 📖 ⛪ 👼 😇 🐑 🐟 🦁 🍞 🍷 🍇 🌾 🌿 🌹 🌸 🌻 🌷 🌈 ☀️ 🌅 🌙 ⭐ ✨ 🌟 🔥 🕯️ 👑 ⚓ 🗝️ 🛡️ ⛵ 🌊 ⛰️ 💧 🎄 🔔 🎶 💛 🤍 💜 💙 🤝 📜 🫶'.split(' ');
const ST_PRE = [
  { n: L('Klassisch', 'Classic'), bg: { t: 'g', a: '#2A3554', b: '#0E1220' }, font: 'lora', color: '#FFFFFF', acc: '#E6BE85', st: [['m', 'licht', .5, .27, .34]] },
  { n: L('Gold', 'Gold'), bg: { t: 'g', a: '#1A1A1A', b: '#000000' }, font: 'cinzel', color: '#F6D49C', acc: '#D4AF37', st: [['m', 'krone', .5, .27, .3]] },
  { n: L('Hell', 'Light'), bg: { t: 'g', a: '#FFFFFF', b: '#ECECF1' }, font: 'playfair', color: '#1E1E22', acc: '#8A5F1E', st: [['m', 'taube', .5, .27, .3]], shadow: 0 },
  { n: L('Handschrift', 'Handwritten'), bg: { t: 'g', a: '#FBE3E8', b: '#E8B9C6' }, font: 'dancing', color: '#5B1F33', acc: '#A02A5A', st: [['e', '🌸', .2, .2, .14], ['e', '🌿', .8, .78, .14], ['e', '🤍', .78, .22, .09]], shadow: 0, size: 1.25 },
  { n: L('Sonnenaufgang', 'Sunrise'), bg: { t: 'g', a: '#F7C978', b: '#D9654B' }, font: 'montserrat', color: '#FFFFFF', acc: '#FFF2D0', st: [['e', '🌅', .5, .24, .2], ['e', '✨', .22, .34, .08]] },
  { n: L('Natur', 'Nature'), bg: { t: 'g', a: '#0B3D2E', b: '#041712' }, font: 'cormorant', color: '#F1F6EC', acc: '#BFDCCB', st: [['m', 'weinstock', .5, .26, .36]], size: 1.15 },
  { n: L('Gemälde', 'Painting'), bg: { t: 'i', id: 'photo_bloch_gethsemane' }, font: 'garamond', color: '#FFFFFF', acc: '#F6D49C', st: [], dim: .45, ty: .72, size: 1.1 },
  { n: L('Himmel', 'Sky'), bg: { t: 'g', a: '#DCEBF8', b: '#A9CBE8' }, font: 'quicksand', color: '#14283A', acc: '#1F5F8F', st: [['e', '🕊️', .5, .25, .2]], shadow: 0 }
];
const artImg = {}; const artLoad = n => artImg[n] || (artImg[n] = loadImg('data/art/' + n + '.webp'));
const tintCache = {};
async function tinted(n, col) { const k = n + col; if (tintCache[k]) return tintCache[k]; const im = await artLoad(n), c = document.createElement('canvas'); c.width = im.width; c.height = im.height; const x = c.getContext('2d'); x.drawImage(im, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = col; x.fillRect(0, 0, c.width, c.height); return tintCache[k] = c; }
const newStudio = () => ({ fmt: DESK ? 'pc' : 'phone', bg: { t: 'g', a: '#2A3554', b: '#0E1220' }, dim: .35, blur: 0, tone: 'none', text: '', ref: '', font: 'lora', size: 1, color: '#FFFFFF', acc: '#E6BE85', align: 'center', bold: 0, ital: 0, box: 'none', shadow: 1, tx: .5, ty: .55, st: [] });
const TONES = { none: '', sw: 'grayscale(1) contrast(1.1)', sepia: 'sepia(.75)', warm: 'saturate(1.25) sepia(.22)', kuehl: 'saturate(.9) hue-rotate(12deg) brightness(1.02)', matt: 'saturate(.65) contrast(.92)' };
async function drawStudio(cv, D, sel) {
  const W = cv.width, H = cv.height, x = cv.getContext('2d'), u = Math.min(W, H); x.save(); x.clearRect(0, 0, W, H);
  if (D.bg.t === 'i') {
    let im = null; try { im = D.bg.data ? await loadImg(D.bg.data) : await loadImg(D.bg.src || await paintingSrc(D.bg.id)); } catch {}
    if (im) { const s = Math.max(W / im.width, H / im.height) * (D.blur ? 1.06 : 1); x.filter = [TONES[D.tone], D.blur ? `blur(${D.blur * u / 100}px)` : ''].filter(Boolean).join(' ') || 'none'; x.drawImage(im, (W - im.width * s) / 2, (H - im.height * s) / 2, im.width * s, im.height * s); x.filter = 'none'; } else { x.fillStyle = '#1A2136'; x.fillRect(0, 0, W, H); }
    if (D.dim) { x.fillStyle = `rgba(0,0,0,${D.dim * .75})`; x.fillRect(0, 0, W, H); }
  } else { const g = x.createLinearGradient(0, 0, W * .5, H); g.addColorStop(0, D.bg.a); g.addColorStop(1, D.bg.b); x.fillStyle = g; x.fillRect(0, 0, W, H); }
  for (const s of D.st) {
    x.save(); x.translate(s.x * W, s.y * H); x.rotate((s.r || 0) * Math.PI / 180); const z = s.s * u;
    if (s.k === 'e') { x.font = `${z}px "Segoe UI Emoji","Apple Color Emoji","Noto Color Emoji",sans-serif`; x.textAlign = 'center'; x.textBaseline = 'middle'; x.fillStyle = '#fff'; x.fillText(s.v, 0, 0); }
    else { try { const im = await tinted(s.v, s.c || D.acc); const q = z / Math.max(im.width, im.height); x.drawImage(im, -im.width * q / 2, -im.height * q / 2, im.width * q, im.height * q); } catch {} }
    x.restore();
  }
  D._t = null;
  if (D.text) {
    const f = FONTS[D.font] || FONTS.lora, fam = f.css, base = u * .062 * D.size * (f.boost || 1) * (D.text.length > 220 ? .72 : D.text.length > 130 ? .85 : 1);
    const ft = `${D.ital ? 'italic ' : ''}${D.bold ? '700 ' : ''}${base}px ${fam}`; try { await document.fonts.load(ft, 'Aä'); } catch {}
    x.font = ft; x.textBaseline = 'alphabetic'; const max = W * (W > H ? .62 : .82), lines = [];
    for (const par of D.text.split('\n')) { let l = ''; for (const w of par.split(' ')) { const t = l ? l + ' ' + w : w; if (x.measureText(t).width > max && l) { lines.push(l); l = w; } else l = t; } lines.push(l); }
    const lh = base * 1.38, rs = base * .56, tw = Math.max(...lines.map(l => x.measureText(l).width)), h = lines.length * lh + (D.ref ? rs * 1.9 : 0), cx = D.tx * W, top = D.ty * H - h / 2, pad = base * .8;
    D._t = { x: cx - tw / 2 - pad, y: top - pad * .7, w: tw + pad * 2, h: h + pad * 1.4 };
    if (D.box !== 'none') { const r = D._t; x.beginPath(); x.roundRect(r.x, r.y, r.w, r.h, base * .6); if (D.box === 'rahmen') { x.strokeStyle = D.acc; x.lineWidth = Math.max(2, u / 320); x.stroke(); } else { x.fillStyle = D.box === 'dunkel' ? 'rgba(0,0,0,.45)' : 'rgba(255,255,255,.72)'; x.fill(); } }
    if (D.shadow) { x.shadowColor = 'rgba(0,0,0,.5)'; x.shadowBlur = base * .28; }
    x.textAlign = D.align; const ax = D.align === 'left' ? cx - tw / 2 : D.align === 'right' ? cx + tw / 2 : cx;
    x.fillStyle = D.color; lines.forEach((l, i) => x.fillText(l, ax, top + base * .95 + i * lh));
    if (D.ref) { x.font = `600 ${rs}px ${/Script|Vibes|Caveat|Satisfy|Pacifico|Cinzel/.test(fam) ? '"Segoe UI", system-ui, sans-serif' : fam}`; x.fillStyle = D.acc; x.fillText(D.ref, ax, top + lines.length * lh + rs * 1.3); }
    x.shadowBlur = 0; x.shadowColor = 'transparent';
  }
  if (sel != null) { x.setLineDash([u / 60, u / 90]); x.lineWidth = u / 260; x.strokeStyle = '#fff'; x.shadowColor = '#000'; x.shadowBlur = 6; const s = sel === 't' ? D._t : (q => q && ({ x: q.x * W - q.s * u * .6, y: q.y * H - q.s * u * .6, w: q.s * u * 1.2, h: q.s * u * 1.2 }))(D.st[sel]); if (s) x.strokeRect(s.x, s.y, s.w, s.h); x.setLineDash([]); }
  x.restore();
}
async function saveImage(cv, name) {
  const N = NATIVE();
  if (DESK) { // PC: direkt als Datei, ohne den Umweg über riesigen Text im Arbeitsspeicher
    const blob = await new Promise(r => cv.toBlob(r, 'image/png')), a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 20000);
    toast(L('Bild gespeichert ✓', 'Picture saved ✓')); return;
  }
  const data = cv.toDataURL('image/png');
  if (N && N.saveImage) { try { await N.saveImage({ name, data: data.split(',')[1] }); toast(L('In der Galerie gespeichert ✓', 'Saved to your gallery ✓')); return; } catch {} }
  const FS = window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.Filesystem;
  if (FS) { try { await FS.writeFile({ path: name, data: data.split(',')[1], directory: 'DOCUMENTS', recursive: true }); toast(L('Gespeichert in „Dokumente“', 'Saved in “Documents”')); return; } catch {} }
  const a = document.createElement('a'); a.href = data; a.download = name; document.body.appendChild(a); a.click(); a.remove(); toast(L('Bild gespeichert ✓', 'Picture saved ✓'));
}
async function setAsWallpaper(cv) {
  const d = cv.toDataURL('image/jpeg', .94).split(',')[1], N = NATIVE();
  try { if (DESK && DESK.wallpaper) { const r = await DESK.wallpaper(d); if (r !== 'ok') throw new Error(r); } else if (N) await N.setWallpaper({ data: d }); else throw new Error('–'); toast(L('Als Hintergrund eingestellt ✓', 'Set as wallpaper ✓')); }
  catch (e) { toast(L('Ging nicht automatisch – bitte Bild speichern und selbst einstellen.', 'Could not be set automatically – please save the picture and set it yourself.')); }
}
let ST = null;
PAGES.studio = async (opts = {}) => {
  if (!ST || opts.fresh) { ST = newStudio(); const v = await dailyVerse(); ST.text = v.text; ST.ref = v.ref; ST.st = [{ k: 'm', v: 'licht', x: .5, y: DESK ? .2 : .27, s: DESK ? .26 : .34, r: 0 }]; }
  if (opts.text) { ST.text = opts.text; ST.ref = opts.ref || ''; }
  if (opts.bg) { ST.bg = opts.bg; ST.st = []; ST.ty = .72; }
  const D = ST; let sel = null, panel = opts.bg ? 'text' : 'vorlage', busy = false, again = false;
  $('#main').innerHTML = `<div class="page studio"><button class="btn small ghost" id="back">‹ Wallpaper</button><h1>${L('Wallpaper-Studio', 'Wallpaper studio')}</h1>
    <div class="stu"><div class="stu-view"><canvas id="stc"></canvas><p class="fine" style="text-align:center">${L('Ziehen zum Verschieben · zwei Finger oder Mausrad für die Größe', 'Drag to move · pinch or mouse wheel to resize')}</p></div>
    <div class="stu-side"><div class="chips" id="stTabs">${[['vorlage', L('Vorlagen', 'Templates')], ['bg', L('Hintergrund', 'Background')], ['text', 'Text'], ['schrift', L('Schrift & Farbe', 'Font & color')], ['sticker', L('Emojis & Motive', 'Emojis & art')], ['format', 'Format']].map(([k, n]) => `<button class="chip" data-p="${k}">${n}</button>`).join('')}</div>
    <div class="card" id="stP"></div>
    <div class="stu-save"><button class="btn" id="stSave">⬇ ${L('Speichern', 'Save')}</button><button class="btn ghost" id="stWall">🖥 ${L('Als Hintergrund', 'Set wallpaper')}</button><button class="btn ghost" id="stWid">◱ ${L('Fürs Widget', 'For the widget')}</button>${NATIVE() ? `<button class="btn ghost" id="stShare">↗ ${L('Teilen', 'Share')}</button>` : ''}</div></div></div></div>`;
  const cv = $('#stc');
  const size = () => { const [w, h] = FMT[D.fmt], k = Math.min(1, 900 / Math.max(w, h)); cv.width = Math.round(w * k); cv.height = Math.round(h * k); cv.style.aspectRatio = w + '/' + h; };
  const draw = async () => { if (busy) { again = true; return; } busy = true; do { again = false; const t = document.createElement('canvas'); t.width = cv.width; t.height = cv.height; await drawStudio(t, D, sel); cv.getContext('2d').clearRect(0, 0, cv.width, cv.height); cv.getContext('2d').drawImage(t, 0, 0); } while (again); busy = false; };
  const full = async () => { const c = document.createElement('canvas'); [c.width, c.height] = FMT[D.fmt]; await drawStudio(c, D, null); return c; };
  const slider = (id, n, v, a, b, s = .01) => `<label class="stu-sl"><span>${n}</span><input type="range" class="range" id="${id}" min="${a}" max="${b}" step="${s}" value="${v}"></label>`;
  const sw16 = (arr, cur, at) => `<div class="stu-cols">${arr.map(c => `<button class="stu-c ${c === cur ? 'on' : ''}" style="background:${c}" data-${at}="${c}" aria-label="${c}"></button>`).join('')}<label class="stu-c stu-own" title="${L('Eigene Farbe', 'Own color')}"><input type="color" data-own="${at}" value="${/^#[0-9A-F]{6}$/i.test(cur) ? cur : '#FFFFFF'}"></label></div>`;
  const show = async p => {
    panel = p; document.querySelectorAll('#stTabs .chip').forEach(b => b.classList.toggle('on', b.dataset.p === p)); const P = $('#stP');
    if (p === 'vorlage') {
      P.innerHTML = `<div class="stu-pre">${ST_PRE.map((x, i) => `<button data-pre="${i}"><canvas width="150" height="210"></canvas><small>${x.n}</small></button>`).join('')}</div><button class="btn ghost full small" id="stRnd" style="margin-top:10px">🎲 ${L('Überrasch mich', 'Surprise me')}</button>`;
      const apply = x => { Object.assign(D, { bg: { ...x.bg }, font: x.font, color: x.color, acc: x.acc, shadow: x.shadow === undefined ? 1 : x.shadow, size: x.size || 1, dim: x.dim || .35, box: 'none', tx: .5, ty: x.ty || (FMT[D.fmt][0] > FMT[D.fmt][1] ? .62 : .56), st: x.st.map(s => ({ k: s[0], v: s[1], x: s[2], y: FMT[D.fmt][0] > FMT[D.fmt][1] ? s[3] * .85 : s[3], s: s[4] * (FMT[D.fmt][0] > FMT[D.fmt][1] ? .8 : 1), r: 0 })) }); sel = null; draw(); };
      P.querySelectorAll('[data-pre]').forEach(async b => { const x = ST_PRE[+b.dataset.pre]; b.onclick = () => apply(x); const T = { ...newStudio(), ...D, text: L('Gott ist die Liebe.', 'God is love.'), ref: '', bg: x.bg, font: x.font, color: x.color, acc: x.acc, shadow: 0, size: 1.7, dim: x.dim || 0, box: 'none', tx: .5, ty: x.ty || .64, st: x.st.map(s => ({ k: s[0], v: s[1], x: s[2], y: s[3], s: s[4] * 1.2 })) }; drawStudio(b.querySelector('canvas'), T, null); });
      $('#stRnd').onclick = async () => { const r = a => a[Math.floor(Math.random() * a.length)], s = r(await load('sayings')), g = r(ST_GRADS), light = parseInt(g[0].slice(1, 3), 16) > 200; apply({ bg: { t: 'g', a: g[0], b: g[1] }, font: r(['lora', 'playfair', 'garamond', 'cormorant', 'cinzel', 'dancing', 'montserrat', 'caveat', 'baskerville']), color: light ? '#1E1E22' : '#FFFFFF', acc: light ? '#8A5F1E' : '#F6D49C', shadow: light ? 0 : 1, st: Math.random() < .55 ? [['m', r((await artList()).motifs).m, .5, .26, .32]] : [['e', r(ST_EMO), .5, .25, .18]] }); D.text = s.de; D.ref = s.src; draw(); };
    } else if (p === 'bg') {
      P.innerHTML = `<div class="stu-row"><button class="btn small ghost" id="stFoto">📷 ${L('Eigenes Foto', 'Own photo')}</button><button class="btn small ghost" id="stGem">🖼 ${L('Gemälde wählen', 'Choose painting')}</button></div><input type="file" accept="image/*" id="stFile" hidden>
        <div class="stu-cols big">${ST_GRADS.map(([a, b]) => `<button class="stu-c" style="background:linear-gradient(150deg,${a},${b})" data-g="${a},${b}"></button>`).join('')}</div>
        <div class="stu-row"><span>${L('Eigener Verlauf', 'Own gradient')}</span><input type="color" id="ga" value="${D.bg.a || '#2A3554'}"><input type="color" id="gb" value="${D.bg.b || '#0E1220'}"></div>
        ${D.bg.t === 'i' ? slider('sDim', L('Abdunkeln', 'Darken'), D.dim, 0, 1) + slider('sBlur', L('Weichzeichnen', 'Blur'), D.blur, 0, 3, .1) + `<div class="chips">${[['none', L('Original', 'Original')], ['sw', L('Schwarz-Weiß', 'Black & white')], ['sepia', 'Sepia'], ['warm', 'Warm'], ['kuehl', L('Kühl', 'Cool')], ['matt', 'Matt']].map(([k, n]) => `<button class="chip ${D.tone === k ? 'on' : ''}" data-tone="${k}">${n}</button>`).join('')}</div>` : ''}<div id="stGems"></div>`;
      P.querySelectorAll('[data-g]').forEach(b => b.onclick = () => { const [a, c] = b.dataset.g.split(','); D.bg = { t: 'g', a, b: c }; draw(); });
      const own = () => { D.bg = { t: 'g', a: $('#ga').value, b: $('#gb').value }; draw(); }; $('#ga').oninput = own; $('#gb').oninput = own;
      $('#stFoto').onclick = () => $('#stFile').click();
      $('#stFile').onchange = async e => { const f = e.target.files[0]; if (!f) return; const url = URL.createObjectURL(f); try { const im = await loadImg(url), k = Math.min(1, 2400 / Math.max(im.width, im.height)), c = document.createElement('canvas'); c.width = im.width * k; c.height = im.height * k; c.getContext('2d').drawImage(im, 0, 0, c.width, c.height); D.bg = { t: 'i', data: c.toDataURL('image/jpeg', .9) }; draw(); show('bg'); } catch { toast(L('Das Bild konnte nicht gelesen werden.', 'The picture could not be read.')); } URL.revokeObjectURL(url); };
      $('#stGem').onclick = async () => { await wpxReady; const A = await artList(); const items = [...A.scenes.map(s => ({ src: 'data/art/scene_' + s.s + '.webp', th: 'data/art/scene_' + s.s + '.webp', n: L(s.de, s.en) })), ...PAINTINGS.map(([id, n]) => ({ id, n })), ...WPX.map(x => ({ src: wpBig(x), th: wpThumb(x.u, 330), n: L(x.de, x.en) }))];
        $('#stGems').innerHTML = `<div class="stu-gems">${items.map((x, i) => `<button data-i="${i}" title="${esc(x.n)}"><img loading="lazy" alt="${esc(x.n)}" ${x.th ? `src="${x.th}"` : `data-pid="${x.id}"`}></button>`).join('')}</div>`;
        document.querySelectorAll('#stGems [data-pid]').forEach(async im => { im.src = await wpSmallId(im.dataset.pid); });
        document.querySelectorAll('#stGems img').forEach(im => im.addEventListener('error', () => { if (im.src && !/_s\.jpg$/.test(im.src)) im.closest('button').remove(); }));
        $('#stGems').onclick = e => { const b = e.target.closest('[data-i]'); if (!b) return; const x = items[+b.dataset.i]; D.bg = { t: 'i', id: x.id, src: x.src }; draw(); }; };
      const sl = (id, k) => { const e = $('#' + id); if (e) e.oninput = () => { D[k] = +e.value; draw(); }; }; sl('sDim', 'dim'); sl('sBlur', 'blur');
      P.querySelectorAll('[data-tone]').forEach(b => b.onclick = () => { D.tone = b.dataset.tone; draw(); show('bg'); });
    } else if (p === 'text') {
      P.innerHTML = `<textarea class="field" id="stT" rows="4" placeholder="${L('Dein Text …', 'Your text …')}">${esc(D.text)}</textarea><input class="field" id="stR" style="margin-top:8px" placeholder="${L('Quelle, z. B. Johannes 3,16', 'Source, e.g. John 3:16')}" value="${esc(D.ref)}">
        <div class="stu-row"><button class="btn small ghost" id="tV">✝ ${L('Tagesvers', 'Daily verse')}</button><button class="btn small ghost" id="tS">❝ ${L('Zufälliger Spruch', 'Random quote')}</button><button class="btn small ghost" id="tF">♥ ${L('Favorit', 'Favorite')}</button></div>
        <div class="stu-row"><input class="field" id="tQ" placeholder="${L('Bibelstelle holen: z. B. Psalm 23,1', 'Get a passage: e.g. Psalm 23:1')}"><button class="btn small" id="tG">${L('Holen', 'Get')}</button></div>`;
      const set = (t, r) => { D.text = t; D.ref = r; $('#stT').value = t; $('#stR').value = r; draw(); };
      $('#stT').oninput = e => { D.text = e.target.value; draw(); }; $('#stR').oninput = e => { D.ref = e.target.value; draw(); };
      let off = 0; $('#tV').onclick = async () => { const v = await dailyVerse(off++); set(v.text, v.ref); };
      $('#tS').onclick = async () => { const a = await load('sayings'), s = a[Math.floor(Math.random() * a.length)]; set(s.de, s.src); };
      let fi = 0; $('#tF').onclick = async () => { const l = favs.list(); if (!l.length) return toast(L('Noch keine Favoriten – Herz bei einem Spruch antippen.', 'No favorites yet – tap the heart on a quote.')); const s = (await load('sayings')).find(x => x.id === l[fi++ % l.length]); if (s) set(s.de, s.src); };
      const get = async () => { const m = $('#tQ').value.trim().match(/^(.*?)(?:\s*[-–]\s*(\d+))?$/), r = parseRef(m[1]); if (!r) return toast(L('Stelle nicht erkannt – z. B. „Johannes 3,16“.', 'Passage not recognized – e.g. “John 3:16”.')); const bk = await bible(S.tr), a = versePos(S.tr, r.b, r.c, r.v || 1), z = m[2] ? versePos(S.tr, r.b, r.c, +m[2]) : a, ch = (bk[r.b - 1] || [])[r.c - 1] || [], t = ch.slice(a - 1, Math.max(a, z)).map(cleanBibleText).join(' '); if (!t) return toast(L('Diesen Vers gibt es nicht.', 'That verse does not exist.')); set(cleanPsalm(t), `${BOOKS[r.b - 1]} ${r.c}${EN_MODE ? ':' : ','}${r.v || 1}${m[2] ? '-' + m[2] : ''}`); };
      $('#tG').onclick = get; $('#tQ').onkeydown = e => { if (e.key === 'Enter') get(); };
    } else if (p === 'schrift') {
      P.innerHTML = `<div class="stu-fonts">${Object.entries(FONTS).map(([k, f]) => `<button class="${D.font === k ? 'on' : ''}" data-f="${k}" style="font-family:${f.css.replace(/"/g, '&quot;')}">${f.n.replace(/ \(.*/, '')}</button>`).join('')}</div>
        ${slider('fS', L('Größe', 'Size'), D.size, .5, 2.4)}<div class="stu-row">${[['left', '⯇'], ['center', '≡'], ['right', '⯈']].map(([k, n]) => `<button class="btn small ${D.align === k ? '' : 'ghost'}" data-al="${k}" aria-label="${k}">${n}</button>`).join('')}<button class="btn small ${D.bold ? '' : 'ghost'}" id="fB"><b>F</b></button><button class="btn small ${D.ital ? '' : 'ghost'}" id="fI"><i>K</i></button><button class="btn small ${D.shadow ? '' : 'ghost'}" id="fSh">${L('Schatten', 'Shadow')}</button></div>
        <span class="lbl">${L('Textfarbe', 'Text color')}</span>${sw16(ST_COL, D.color, 'col')}<span class="lbl">${L('Akzent (Quelle, Motive)', 'Accent (source, art)')}</span>${sw16(ST_COL, D.acc, 'acc')}
        <span class="lbl">${L('Textfeld', 'Text box')}</span><div class="chips">${[['none', L('Keins', 'None')], ['dunkel', L('Dunkel', 'Dark')], ['hell', L('Hell', 'Light')], ['rahmen', L('Rahmen', 'Frame')]].map(([k, n]) => `<button class="chip ${D.box === k ? 'on' : ''}" data-box="${k}">${n}</button>`).join('')}</div>`;
      const re = () => { draw(); const y = P.querySelector('.stu-fonts').scrollLeft; show('schrift'); P.querySelector('.stu-fonts').scrollLeft = y; };
      P.querySelectorAll('[data-f]').forEach(b => b.onclick = () => { D.font = b.dataset.f; re(); }); $('#fS').oninput = e => { D.size = +e.target.value; draw(); };
      P.querySelectorAll('[data-al]').forEach(b => b.onclick = () => { D.align = b.dataset.al; re(); }); $('#fB').onclick = () => { D.bold = !D.bold; re(); }; $('#fI').onclick = () => { D.ital = !D.ital; re(); }; $('#fSh').onclick = () => { D.shadow = !D.shadow; re(); };
      P.querySelectorAll('[data-col]').forEach(b => b.onclick = () => { D.color = b.dataset.col; re(); }); P.querySelectorAll('[data-acc]').forEach(b => b.onclick = () => { D.acc = b.dataset.acc; re(); });
      P.querySelectorAll('[data-own]').forEach(i => i.oninput = () => { D[i.dataset.own === 'col' ? 'color' : 'acc'] = i.value; draw(); }); P.querySelectorAll('[data-box]').forEach(b => b.onclick = () => { D.box = b.dataset.box; re(); });
    } else if (p === 'sticker') {
      const A = await artList(), s = typeof sel === 'number' ? D.st[sel] : null, ms = [...new Set(A.motifs.map(m => m.m))];
      P.innerHTML = `${s ? `<div class="stu-sel">${slider('kS', L('Größe', 'Size'), s.s, .04, 1)}${slider('kR', L('Drehen', 'Rotate'), s.r || 0, -180, 180, 1)}<div class="stu-row"><button class="btn small ghost" id="kD">🗑 ${L('Entfernen', 'Remove')}</button><button class="btn small ghost" id="kC">⧉ ${L('Verdoppeln', 'Duplicate')}</button></div></div>` : `<p class="fine">${L('Antippen zum Hinzufügen. Im Bild antippen, um Größe und Drehung zu ändern.', 'Tap to add. Tap it in the picture to change size and rotation.')}</p>`}
        <div class="stu-emo">${ST_EMO.map(e => `<button data-e="${e}">${e}</button>`).join('')}</div><span class="lbl">${L('Gezeichnete Motive', 'Drawn art')}</span>
        <div class="stu-emo art">${['jesuslinie', 'jesusprofil', ...ms].map(m => `<button data-m="${m}"><i style="-webkit-mask-image:url(data/art/${m}.webp);mask-image:url(data/art/${m}.webp)"></i></button>`).join('')}</div>`;
      const add = (k, v, z) => { D.st.push({ k, v, x: .5, y: cv.width > cv.height ? .18 : .26, s: z, r: 0 }); sel = D.st.length - 1; draw(); show('sticker'); };
      P.querySelectorAll('[data-e]').forEach(b => b.onclick = () => add('e', b.dataset.e, .16)); P.querySelectorAll('[data-m]').forEach(b => b.onclick = () => add('m', b.dataset.m, /jesus/.test(b.dataset.m) ? .7 : .32));
      if (s) { $('#kS').oninput = e => { s.s = +e.target.value; draw(); }; $('#kR').oninput = e => { s.r = +e.target.value; draw(); }; $('#kD').onclick = () => { D.st.splice(sel, 1); sel = null; draw(); show('sticker'); }; $('#kC').onclick = () => { D.st.push({ ...s, x: Math.min(.95, s.x + .08), y: Math.min(.95, s.y + .05) }); sel = D.st.length - 1; draw(); show('sticker'); }; }
    } else if (p === 'format') {
      P.innerHTML = `<div class="stu-row" style="flex-wrap:wrap">${Object.entries(FMT).map(([k, [w, h, n]]) => `<button class="stu-fmt ${D.fmt === k ? 'on' : ''}" data-fm="${k}"><i style="aspect-ratio:${w}/${h}"></i>${n}<small>${w}×${h}</small></button>`).join('')}</div><button class="btn small ghost" id="stNew" style="margin-top:12px">↺ ${L('Neu anfangen', 'Start over')}</button>`;
      P.querySelectorAll('[data-fm]').forEach(b => b.onclick = () => { D.fmt = b.dataset.fm; size(); draw(); show('format'); }); $('#stNew').onclick = () => PAGES.studio({ fresh: true });
    }
  };
  $('#stTabs').onclick = e => { const b = e.target.closest('[data-p]'); if (b) show(b.dataset.p); };
  // Ziehen, Zoomen
  const pts = new Map(); let grab = null;
  const pos = e => { const r = cv.getBoundingClientRect(); return [(e.clientX - r.left) / r.width, (e.clientY - r.top) / r.height]; };
  const hit = ([x, y]) => { const W = cv.width, H = cv.height, u = Math.min(W, H); for (let i = D.st.length - 1; i >= 0; i--) { const s = D.st[i], z = Math.max(s.s * u * .55, u * .05); if (Math.abs(x * W - s.x * W) < z && Math.abs(y * H - s.y * H) < z) return i; } const t = D._t2 || null; return t && x * W > t.x && x * W < t.x + t.w && y * H > t.y && y * H < t.y + t.h ? 't' : null; };
  const scale = f => { if (typeof sel === 'number') { const s = D.st[sel]; s.s = Math.min(1.4, Math.max(.03, s.s * f)); } else { D.size = Math.min(2.6, Math.max(.4, D.size * f)); } draw(); };
  cv.onpointerdown = e => { e.preventDefault(); cv.setPointerCapture(e.pointerId); pts.set(e.pointerId, pos(e)); if (pts.size > 1) { grab = null; return; } D._t2 = D._t; const p = pos(e), h = hit(p); sel = h; if (h !== null) { const o = h === 't' ? [D.tx, D.ty] : [D.st[h].x, D.st[h].y]; grab = { h, dx: o[0] - p[0], dy: o[1] - p[1] }; } draw(); if (typeof h === 'number') show('sticker'); };
  cv.onpointermove = e => { if (!pts.has(e.pointerId)) return; const old = [...pts.values()], p = pos(e); pts.set(e.pointerId, p); if (pts.size === 2) { const d = a => Math.hypot(a[0][0] - a[1][0], (a[0][1] - a[1][1]) * cv.height / cv.width), b = [...pts.values()]; if (d(old) > .01) scale(d(b) / d(old)); return; } if (!grab) return; let x = Math.min(1, Math.max(0, p[0] + grab.dx)), y = Math.min(1, Math.max(0, p[1] + grab.dy)); if (Math.abs(x - .5) < .015) x = .5; if (grab.h === 't') { D.tx = x; D.ty = y; } else { D.st[grab.h].x = x; D.st[grab.h].y = y; } draw(); };
  cv.onpointerup = cv.onpointercancel = e => { pts.delete(e.pointerId); grab = null; };
  cv.addEventListener('wheel', e => { e.preventDefault(); scale(e.deltaY < 0 ? 1.06 : 1 / 1.06); }, { passive: false });
  $('#back').onclick = () => go('wallpaper');
  const fname = () => 'Jesus-Wallpaper-' + Date.now().toString(36) + '.png';
  const guard = fn => async () => { sel = null; draw(); try { await fn(await full()); } catch (e) { toast(L('Das hat nicht geklappt: ', 'That did not work: ') + String(e.message || e).slice(0, 80)); } };
  $('#stSave').onclick = guard(c => saveImage(c, fname())); $('#stWall').onclick = guard(setAsWallpaper);
  $('#stWid').onclick = guard(async c => { await setWidgetPicture(c); toast(L('Bild fürs Widget übernommen ✓', 'Picture set for the widget ✓')); });
  const sh = $('#stShare'); if (sh) sh.onclick = guard(async c => { await NATIVE().shareImage({ name: fname(), data: c.toDataURL('image/png').split(',')[1] }); });
  size(); await draw(); show(panel);
};
let ART = null; async function artList() { return ART || (ART = await (await fetch('data/art.json')).json()); }

// Wallpaper-Seite: Studio ganz oben, dazu alle gezeichneten Motive wie auf dem iPhone
const _wp28 = PAGES.wallpaper;
PAGES.wallpaper = async (opts = {}) => {
  if (opts.f === 'motive') {
    const A = await artList(), items = [...A.scenes.map(s => ({ n: L(s.de, s.en), bg: { t: 'i', src: 'data/art/scene_' + s.s + '.webp' }, img: 'data/art/scene_' + s.s + '.webp' })), { n: 'Jesus', a: '#1A1A20', b: '#0B0B0D', m: 'jesuslinie' }, { n: 'Jesus · Gold', a: '#3A2618', b: '#1A1420', m: 'jesuslinie', c: '#F1D3A1' }, { n: L('Jesus · Hell', 'Jesus · Light'), a: '#F7F2E9', b: '#EADFCB', m: 'jesuslinie', c: '#2A2430' }, { n: L('Profil', 'Profile'), a: '#15171F', b: '#0B0B0D', m: 'jesusprofil' }, ...A.motifs.map(m => ({ n: L(m.de, m.en), a: m.a, b: m.b, m: m.m, c: m.light ? '#5A4527' : '#F6E3C0' }))];
    await _wp28({ f: 'farben' });
    $('#main .wp-grid').innerHTML = items.map((x, i) => `<button class="wp" data-mo="${i}" style="${x.img ? '' : `background:linear-gradient(180deg,${x.a},${x.b})`}">${x.img ? `<img alt="" loading="lazy" src="${x.img}">` : `<i class="wp-m" style="background:${x.c || '#fff'};-webkit-mask-image:url(data/art/${x.m}.webp);mask-image:url(data/art/${x.m}.webp)"></i>`}<span>${esc(x.n)}</span></button>`).join('');
    document.querySelectorAll('[data-mo]').forEach(b => b.onclick = async () => { const x = items[+b.dataset.mo]; await PAGES.studio({ fresh: true }); Object.assign(ST, x.img ? { bg: x.bg, st: [], ty: .74 } : { bg: { t: 'g', a: x.a, b: x.b }, acc: x.c || '#FFFFFF', color: x.c === '#5A4527' || x.c === '#2A2430' ? '#2A2216' : '#FFFFFF', shadow: x.c === '#5A4527' || x.c === '#2A2430' ? 0 : 1, st: [{ k: 'm', v: x.m, x: .5, y: .34, s: /jesus/.test(x.m) ? .95 : .55, r: 0 }], ty: .74 }); PAGES.studio(); });
  } else await _wp28(opts);
  const chips = $('#main .chips'); if (chips) { chips.insertAdjacentHTML('beforeend', `<button class="chip ${opts.f === 'motive' ? 'on' : ''}" id="fMo">${L('Motive', 'Drawings')}</button>`); if (opts.f === 'motive') chips.querySelectorAll('[data-f]').forEach(b => b.classList.remove('on')); $('#fMo').onclick = () => PAGES.wallpaper({ f: 'motive' });
    chips.insertAdjacentHTML('beforebegin', `<button class="card stu-hero" id="toStudio"><span>🎨</span><div><b>${L('Eigenes Wallpaper gestalten', 'Design your own wallpaper')}</b><small>${L('Verse, Farben, Schriften, Emojis, eigene Fotos – für Handy, PC und Insta', 'Verses, colors, fonts, emojis, your photos – for phone, PC and Insta')}</small></div><i class="chev">›</i></button>`); $('#toStudio').onclick = () => go('studio'); }
};
const _wpEd = wallpaperEditor;
wallpaperEditor = async function (bg) {
  await _wpEd(bg); const s = $('#wpSave'); if (!s) return;
  const b = document.createElement('button'); b.className = 'btn ghost full'; b.style.marginTop = '8px'; b.textContent = '🎨 ' + L('Im Studio weiter gestalten', 'Keep designing in the studio');
  b.onclick = () => { closeSheet(); go('studio', { bg: bg.type === 'img' ? { t: 'i', id: bg.id, src: bg.src } : { t: 'g', a: bg.a, b: bg.b } }); }; s.after(b);
  s.onclick = () => saveImage($('#wpc'), 'Jesus-Wallpaper-' + bg.n.replace(/[^A-Za-zÄÖÜäöü]+/g, '-') + '.png');
};

// ---------- WIDGETS ----------
// Woran wir an diesem Tag denken – ein kurzer Satz für Kalender-Widgets
const WHY = { Heiligabend: ['Wir denken an die Geburt Jesu.', 'We remember the birth of Jesus.'], Christfest: ['Weihnachten: Gott wird Mensch – Jesus ist geboren.', 'Christmas: God becomes man – Jesus is born.'], Stephanus: ['Wir denken an Stephanus, den ersten Märtyrer.', 'We remember Stephen, the first martyr.'], Karfreitag: ['Wir denken daran, dass Jesus am Kreuz für uns starb.', 'We remember that Jesus died for us on the cross.'], Ostersonntag: ['Christus ist auferstanden – das Grab ist leer!', 'Christ is risen – the tomb is empty!'] };
const eventWhy = e => WHY[e.t] ? WHY[e.t][EN_MODE ? 1 : 0] : e.kind === 'antiphon' ? L('Alter Adventsruf: Die Kirche ruft Christus bei einem seiner Namen.', 'Ancient Advent call: the church calls Christ by one of his names.') : (window.T ? window.T(e.info || '') : e.info || '');
async function widgetPayload() {
  await content(); const vs = await load('daily_verses'), says = await load('sayings'), now = new Date(), days = [], cal = {}, ci = {};
  const nice = s => s.replace(/\s+/g, ' ').trim();
  for (let i = 0; i < 60; i++) {
    const d = addDays(now, i), v = vs[dayIndex(d) % vs.length], s = says[(dayIndex(d) * 7 + d.getFullYear()) % says.length], noon = new Date(d.getFullYear(), d.getMonth(), d.getDate(), 12);
    days.push({ d: WDG.key(d), v: [nice(cleanPsalm(EN_MODE ? v.text_en : v.text_de)), `${BOOKS[v.b - 1]} ${v.c}${EN_MODE ? ':' : ','}${EN_MODE ? v.v : v.v + shiftOf(v.b, v.c)}`], s: [nice(s.de), s.src], t: tasksToday(noon.getTime()).map(t => (window.T ? window.T(t.t) : t.t)), z: window.T ? window.T(season(d)[0]) : season(d)[0] });
  }
  for (let y = now.getFullYear(); y <= now.getFullYear() + 1; y++) for (const e of churchEvents(y)) if (e.kind !== 'history') { const k = WDG.key(e.d); if (!cal[k]) { cal[k] = window.T ? window.T(e.t) : e.t; ci[k] = eventWhy(e); } }
  const lvl = Game.level(), ranks = CONTENT.ranks, r = ranks[lvl - 1], nx = ranks[lvl], f = favs.list()[0], fs = f && says.find(x => x.id === f), done = {}, tk = tasksToday();
  done[Game.today()] = (Game.d.done[Game.today()] || []).map(id => tk.findIndex(t => t.id === id)).filter(i => i >= 0);
  const bk = await bible(S.tr), ch = ((bk[S.pos.b - 1] || [])[S.pos.c - 1] || []);
  return { v: 1, lang: EN_MODE ? 'en' : 'de', days, cal, ci, done, candles: Candle.n(), flame: candleColor(), fav: fs ? [nice(fs.de), fs.src] : null, w: weatherNow(), bible: [`${BOOKS[S.pos.b - 1]} ${S.pos.c}`, nice(cleanPsalm(ch.slice(0, 8).map(cleanBibleText).join(' '))).slice(0, 420)],
    rank: { l: lvl, of: ranks.length, n: r.n, d: r.d, xp: Game.d.xp, p: nx ? Math.max(3, Math.min(100, Math.round((Game.d.xp - r.xp) / (nx.xp - r.xp) * 100))) : 100, s: Game.streakNow(), sl: Game.d.last || '' } };
}
let _wsT = null;
// ---------- Wetter ----------
const weatherNow = () => { const c = store.get('wcity', null), d = store.get('wdata', null); return c && d && d.lat === c.lat && d.lon === c.lon ? d : c; };
async function syncWeather() { const c = store.get('wcity', null); if (!c) return; try { const o = store.get('wdata', null), n = await WDG.loadWeather(c, o); if (n && (!o || n.at !== o.at)) { store.set('wdata', n); syncWidgets(); } } catch { } }
setTimeout(syncWeather, 3000); setInterval(syncWeather, 20 * 60000);
function chooseCity(done) {
  const c = store.get('wcity', null);
  sheet(`<h1 style="margin-top:0">${L('Ort für das Wetter', 'City for the weather')}</h1><p class="muted" style="line-height:1.5">${L('Gib deinen Ort ein. Die App fragt nicht nach deinem genauen Standort.', 'Enter your city. The app never asks for your exact location.')}</p>
    <div class="row" style="gap:8px"><input id="wcQ" class="field" style="flex:1;margin:0" placeholder="${L('Ort oder Postleitzahl', 'City or postcode')}" value=""><button class="btn" id="wcGo">${L('Suchen', 'Search')}</button></div><div id="wcR" style="margin-top:10px"></div>
    ${c ? `<button class="btn ghost full" id="wcX" style="margin-top:10px">${L('Wetter ausschalten', 'Turn weather off')} (${esc(c.city)})</button>` : ''}
    <p class="fine">${L('Wetterdaten: Open-Meteo.com (CC BY 4.0). An den Dienst gehen nur der gewählte Ort und, wie bei jedem Abruf im Internet, deine IP-Adresse.', 'Weather data by Open-Meteo.com (CC BY 4.0). Only the chosen city and, as with any request, your IP address are sent to the service.')}</p>`);
  const find = async () => { const q = $('#wcQ').value.trim(), R = $('#wcR'); if (q.length < 2) return; R.innerHTML = `<span class="muted">${L('Suche …', 'Searching …')}</span>`;
    try { const l = await WDG.searchCity(q, EN_MODE); if (!R.isConnected) return; R.innerHTML = l.length ? l.map((x, i) => `<button class="list-item" data-ci="${i}"><div class="grow"><b>${esc(x.city)}</b><small>${esc(x.sub)}</small></div><span class="chev">›</span></button>`).join('') : `<span class="muted">${L('Nichts gefunden', 'Nothing found')}</span>`;
      R.querySelectorAll('[data-ci]').forEach(b => b.onclick = async () => { const x = l[+b.dataset.ci]; store.set('wcity', { city: x.city, lat: x.lat, lon: x.lon }); closeSheet(); await syncWeather(); syncWidgets(); toast(L('Wetter für ', 'Weather for ') + x.city + ' ✓'); if (done) done(); }); }
    catch { R.innerHTML = `<span class="muted">${L('Keine Verbindung zum Wetterdienst.', 'Could not reach the weather service.')}</span>`; } };
  $('#wcGo').onclick = find; $('#wcQ').onkeydown = e => { if (e.key === 'Enter') find(); };
  const x = $('#wcX'); if (x) x.onclick = () => { store.set('wcity', null); store.set('wdata', null); syncWidgets(); closeSheet(); if (done) done(); };
}
function syncWidgets() { clearTimeout(_wsT); _wsT = setTimeout(pushWidgets, 700); }
async function pushWidgets() { try { const p = await widgetPayload(); store.set('wpay', p); const N = NATIVE(); if (N) await N.update({ json: JSON.stringify({ ...p, style: store.get('wstyle', {}), styleAll: store.get('wstyleAll', 'nacht'), styles: WDG.styles }) }); } catch (e) { console.warn('widgets', e); } }
async function setWidgetPicture(cv) {
  const k = Math.min(1, 1400 / Math.max(cv.width, cv.height)), c = document.createElement('canvas'); c.width = cv.width * k; c.height = cv.height * k; c.getContext('2d').drawImage(cv, 0, 0, c.width, c.height);
  const d = c.toDataURL('image/jpeg', .86); store.set('wpic', d); const N = NATIVE(); if (N) await N.setPicture({ data: d.split(',')[1] }); syncWidgets();
}
// Alles, was in Widgets steht, wird beim Ändern sofort weitergegeben
const W_KEYS = new Set(['pos', 'tr', 'lang', 'candles', 'candle', 'wcity', 'wdata', 'wstyle', 'wstyleAll', 'game']);
const _set28 = store.set; store.set = function (k, v) { _set28.call(store, k, v); if (W_KEYS.has(k)) syncWidgets(); };
/** Sofort statt nach kurzer Pause – z. B. wenn die App gerade verlassen wird */
async function flushWidgets() { clearTimeout(_wsT); await pushWidgets(); }
async function pullCandles() { const N = NATIVE(); if (!N || !N.takeCandles) return; try { const r = await N.takeCandles(); if (r && r.n > 0) { Candle.add(r.n); if ($('#flameBtn')) PAGES.spiele({ g: 'candle' }); } } catch { } }
const _save28 = Game.save; Game.save = function () { _save28.call(this); syncWidgets(); };
PAGES.widgets = async () => {
  const p = await widgetPayload(); store.set('wpay', p); p.pic = store.get('wpic', null); const st = store.get('wstyle', {}), all = store.get('wstyleAll', 'nacht'), open = DESK && DESK.wdg ? await DESK.wdg('list') : [];
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ ${L('Mehr', 'More')}</button><h1>Widgets</h1>
    <p class="sub">${DESK ? L('Lege Widgets auf deinen Desktop. Du kannst sie frei verschieben, größer ziehen und umfärben.', 'Put widgets on your desktop. Move, resize and recolor them freely.') : L('Lege Widgets auf deinen Startbildschirm. Lange drücken zum Vergrößern.', 'Put widgets on your home screen. Long-press to resize.')}</p>
    <h2>${L('Farbe für alle', 'Color for all')}</h2><div class="stu-cols big">${Object.entries(WDG.styles).map(([k, s]) => `<button class="stu-c ${k === all ? 'on' : ''}" style="background:linear-gradient(150deg,${s[0]},${s[1]})" data-ws="${k}" title="${s[EN_MODE ? 5 : 4]}" aria-label="${s[EN_MODE ? 5 : 4]}"></button>`).join('')}</div>
    <div class="wg-grid">${Object.entries(WDG.kinds).map(([k, n]) => `<div class="card wg-card"><div class="wg-prev" data-wp="${k}"></div><div class="row" style="justify-content:space-between;margin-top:10px"><b>${n[2]} ${n[EN_MODE ? 1 : 0]}</b><span class="row" style="gap:6px"><button class="ico-btn" data-wc="${k}" title="${L('Farbe wechseln', 'Change color')}" aria-label="${L('Farbe wechseln', 'Change color')}">◐</button>
      <button class="btn small ${open.includes(k) ? 'ghost' : ''}" data-wa="${k}">${open.includes(k) ? L('Entfernen', 'Remove') : L('Hinzufügen', 'Add')}</button></span></div>${k === 'picture' ? `<button class="src-link" id="wPic" style="margin-top:8px">🎨 ${L('Eigenes Bild gestalten', 'Design your own picture')} ›</button>` : k === 'weather' ? `<button class="src-link" id="wCity" style="margin-top:8px">📍 ${store.get('wcity', null) ? L('Ort ändern', 'Change city') : L('Ort wählen', 'Choose city')} ›</button>` : k === 'fav' ? `<button class="src-link" id="wFav" style="margin-top:8px">♥ ${L('Lieblingsspruch wählen', 'Choose a favorite quote')} ›</button>` : ''}</div>`).join('')}</div>
    ${DESK ? `<div class="card set-card" style="margin-top:14px"><div class="set-row"><span>${L('Widgets beim Hochfahren anzeigen', 'Show widgets at system start')}<small>${L('Die App startet dann unsichtbar im Hintergrund', 'The app then starts hidden in the background')}</small></span>${sw('wAuto', (await DESK.state()).autostart)}</div></div>` : ''}</div>`;
  const paint = () => document.querySelectorAll('[data-wp]').forEach(x => WDG.mount(x, x.dataset.wp, p, (store.get('wstyle', {}))[x.dataset.wp] || all)); paint(); if (document.fonts && document.fonts.ready) document.fonts.ready.then(paint);
  $('#back').onclick = () => go('mehr');
  document.querySelectorAll('[data-ws]').forEach(b => b.onclick = () => { store.set('wstyleAll', b.dataset.ws); store.set('wstyle', {}); syncWidgets(); PAGES.widgets(); });
  document.querySelectorAll('[data-wc]').forEach(b => b.onclick = () => { const s = store.get('wstyle', {}), ks = Object.keys(WDG.styles), k = b.dataset.wc; s[k] = ks[(ks.indexOf(s[k] || all) + 1) % ks.length]; store.set('wstyle', s); syncWidgets(); WDG.mount(b.closest('.wg-card').querySelector('.wg-prev'), k, p, s[k]); });
  document.querySelectorAll('[data-wa]').forEach(b => b.onclick = async () => {
    const k = b.dataset.wa, N = NATIVE(); if (k === 'weather' && !store.get('wcity', null) && !open.includes(k)) { chooseCity(async () => { await PAGES.widgets(); const n = document.querySelector('[data-wa="weather"]'); if (n && store.get('wcity', null)) n.click(); }); return; }
    if (DESK && DESK.wdg) { await DESK.wdg(open.includes(k) ? 'close' : 'add', k); PAGES.widgets(); return; }
    try { syncWidgets(); const r = await N.pin({ kind: k }); if (!r.ok) throw 0; } catch { sheet(`<h1 style="margin-top:0">${L('Widget hinzufügen', 'Add widget')}</h1><p style="line-height:1.6">${L('Drücke lange auf eine freie Stelle deines Startbildschirms, wähle „Widgets“ und dann „Jesus“.', 'Long-press an empty spot on your home screen, choose “Widgets” and then “Jesus”.')}</p>`); }
  });
  const wc = $('#wCity'); if (wc) wc.onclick = () => chooseCity(() => PAGES.widgets()); const wp = $('#wPic'); if (wp) wp.onclick = () => go('studio'); const wf = $('#wFav'); if (wf) wf.onclick = () => go('sprueche');
  const wa = $('#wAuto'); if (wa) wa.onclick = async () => { await DESK.set('autostart', !(await DESK.state()).autostart); PAGES.widgets(); };
};

// ---------- App-Symbol (Android, Windows, Mac) ----------
const APP_ICONS = { standard: ['Kreuz', 'Cross'], morgenrot: ['Jesus · Morgenrot', 'Jesus · Dawn'], salbei: ['Jesus · Salbei', 'Jesus · Sage'], lavendel: ['Jesus · Lavendel', 'Jesus · Lavender'], gold: ['Jesus · Gold', 'Jesus · Gold'], nacht: ['Jesus · Nacht', 'Jesus · Night'], ozean: ['Ozean', 'Ocean'], bordeaux: ['Bordeaux', 'Bordeaux'], purpur: ['Purpur', 'Purple'], smaragd: ['Smaragd', 'Emerald'], hell: ['Hell', 'Light'], schwarz: ['Schwarz & Gold', 'Black & gold'],
  fisch: ['Fisch', 'Fish'], taube: ['Taube', 'Dove'], kerze: ['Kerze', 'Candle'], herz: ['Herz & Kreuz', 'Heart & cross'], graphit: ['Graphit', 'Graphite'], stein: ['Stein', 'Stone'], anker: ['Anker', 'Anchor'], bibel: ['Bibel', 'Bible'], strahlen: ['Licht', 'Light rays'], alphaomega: ['Alpha & Omega', 'Alpha & Omega'], chirho: ['Christusmonogramm', 'Chi-Rho'], krone: ['Krone', 'Crown'] };
PAGES.symbole = () => {
  const cur = store.get('appIcon', 'standard');
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ ${L('Mehr', 'More')}</button><h1>${L('App-Symbol', 'App icon')}</h1><p class="sub">${DESK ? L('Gilt für Fenster und Taskleiste, solange die App läuft.', 'Used for the window and taskbar while the app is running.') : L('Der Startbildschirm braucht nach dem Wechsel ein paar Sekunden. Manche Handys schließen die App dabei kurz.', 'The home screen needs a few seconds after the change. Some phones briefly close the app.')}</p>
    <div class="badges">${Object.entries(APP_ICONS).map(([k, n]) => `<button class="badge on ${k === cur ? 'sel' : ''}" data-ic="${k}"><img src="data/icons/${k}.png" alt="" style="width:64px;height:64px;border-radius:15px"><small>${n[EN_MODE ? 1 : 0]}</small></button>`).join('')}</div></div>`;
  $('#back').onclick = () => go('mehr');
  document.querySelectorAll('[data-ic]').forEach(b => b.onclick = async () => { const k = b.dataset.ic; store.set('appIcon', k); try { if (DESK && DESK.icon) await DESK.icon(k); else if (NATIVE()) await NATIVE().setIcon({ name: k }); toast(L('App-Symbol geändert ✓', 'App icon changed ✓')); } catch { toast(L('Das Symbol konnte nicht geändert werden.', 'The icon could not be changed.')); } PAGES.symbole(); });
};

// ---------- „Mehr“: neue Einträge ----------
const _mehr28 = PAGES.mehr;
PAGES.mehr = async opts => {
  await _mehr28(opts); const c = [...document.querySelectorAll('#main .page .card')].find(x => x.querySelector('[data-tab="sprueche"]')); if (!c || $('#toWid')) return;
document.querySelector('#main h1').insertAdjacentHTML('afterend', `<button class="card more-ki" id="moreKi"><span class="mk-ic">✨</span><span class="grow"><b>${L('Bibel-KI', 'Bible AI')}</b><small>${L('Frag alles zur Bibel, mit Stellen zum Nachlesen', 'Ask anything about the Bible, with verses to look up')}</small></span><span class="chev">›</span></button>`); $('#moreKi').onclick = () => go('ki', { page: true });
  c.insertAdjacentHTML('beforeend', `<button class="list-item" id="toStu"><span class="gold">🎨</span><div class="grow"><b>${L('Wallpaper-Studio', 'Wallpaper studio')}</b><small>${L('Eigene Bilder mit Versen, Schriften und Emojis', 'Your own pictures with verses, fonts and emojis')}</small></div><span class="chev">›</span></button>
    <button class="list-item" id="toWid"><span class="gold">◱</span><div class="grow"><b>Widgets</b><small>${L('Uhr, Wetter, Vers, Kalender, Aufgaben, Rang, Bild', 'Clock, weather, verse, calendar, tasks, rank, picture')}</small></div><span class="chev">›</span></button>
    <button class="list-item" id="toQz"><span class="gold">🔥</span><div class="grow"><b>${L('Bibel-Quiz', 'Bible quiz')}</b><small>${L('Fast 400 Fragen – leicht bis schwer', 'Almost 400 questions – easy to hard')}</small></div><span class="chev">›</span></button>
    <button class="list-item" id="toIc"><span class="gold">✝</span><div class="grow"><b>${L('App-Symbol', 'App icon')}</b><small>${L('24 Symbole zur Auswahl', '24 icons to choose from')}</small></div><span class="chev">›</span></button>`);
  $('#toStu').onclick = () => go('studio'); $('#toWid').onclick = () => go('widgets'); $('#toQz').onclick = () => go('quizwahl'); $('#toIc').onclick = () => go('symbole');
};

// ---------- Start ----------
// Jesus-Knopf verdeckt im Studio nichts
const _go28 = go; go = function (t, ...a) { document.documentElement.classList.toggle('no-fab', ['studio', 'widgets', 'quizwahl', 'symbole', 'toene', 'ki'].includes(t)); return _go28(t, ...a); };
const W_PAGES = ['toene', 'heute', 'kalender', 'wachsen', 'sprueche', 'bibel', 'wallpaper', 'widgets'];
const openFrom = p => { if (W_PAGES.includes(p)) go(p); };
if (DESK && DESK.onOpen) DESK.onOpen(openFrom);
document.addEventListener('DOMContentLoaded', () => {
  setTimeout(syncWidgets, 1500); setInterval(syncWidgets, 10 * 60000); window.addEventListener('focus', syncWidgets); window.addEventListener('pagehide', flushWidgets);
  if (DESK && DESK.icon && store.get('appIcon', 'standard') !== 'standard') DESK.icon(store.get('appIcon'));
  const N = NATIVE(); if (N) { N.getOpen().then(r => openFrom(r.page)).catch(() => {}); pullCandles(); document.addEventListener('visibilitychange', () => { if (document.hidden) flushWidgets(); else { pullCandles(); syncWeather(); N.getOpen().then(r => openFrom(r.page)).catch(() => {}); syncWidgets(); } }); }
});
