// v2.6 (Instanz A): mehr Farben – kräftig und dezent/grau
(function () {
  const more = {
    ozean: ['#8CC8F0', 'Ozean', 'Ocean'], petrol: ['#7CC8CF', 'Petrol', 'Petrol'], sonne: ['#F2D36B', 'Sonne', 'Sun'], koralle: ['#FFAE98', 'Koralle', 'Coral'],
    minze: ['#A2E8CF', 'Minze', 'Mint'], himbeere: ['#F09AC8', 'Himbeere', 'Raspberry'], mitternacht: ['#A9B9F5', 'Mitternacht', 'Midnight'], wueste: ['#E8CFA2', 'Wüste', 'Desert'],
    graphit: ['#C4C7CC', 'Graphit', 'Graphite'], nebel: ['#B9C1CC', 'Nebel', 'Mist'], stein: ['#CFC8BF', 'Stein', 'Stone'], asche: ['#A9A9AE', 'Asche', 'Ash'],
    sand: ['#D9C7AA', 'Sand', 'Sand'], taupe: ['#C9B8AE', 'Taupe', 'Taupe'], leinen: ['#E3DAC6', 'Leinen', 'Linen'], moos: ['#B8C6A8', 'Moos', 'Moss'],
    daemmerung: ['#B4BADA', 'Dämmerung', 'Dusk'], rosenholz: ['#DDB8BC', 'Rosenholz', 'Rosewood'], schilf: ['#B5CAC1', 'Schilf', 'Reed'], perle: ['#D6D2DE', 'Perle', 'Pearl']
  };
  const en = window.APP_LANG === 'en';
  for (const [k, [c, de, e]] of Object.entries(more)) { if (!ACCENTS[k]) { ACCENTS[k] = c; ACCENT_NAMES[k] = en ? e : de; } }
  if (en) Object.assign(ACCENT_NAMES, { salbei: 'Sage', lavendel: 'Lavender', himmel: 'Sky', glut: 'Ember', purpur: 'Purple', tuerkis: 'Turquoise', smaragd: 'Emerald', rubin: 'Ruby', kupfer: 'Copper', silber: 'Silver' });
  if (typeof applyLook === 'function') try { applyLook(); } catch (e) {}
})();

// 350 gemeinfreie Gemälde (Wikimedia Commons) – werden erst beim Anschauen geladen
const WPX = [];
const wpxReady = fetch('data/paintings_extra.json').then(r => r.json()).then(d => { WPX.push(...d); }).catch(() => {});
const wpBig = x => (x.w > 1920 ? wpThumb(x.u, 1920) : x.u); // nie das riesige Original laden
const wpSmallId = id => new Promise(ok => { const i = new Image(), s = 'data/img/' + id + '_s.jpg'; i.onload = () => ok(s); i.onerror = () => { const u = PAINT_WEB[id]; ok(u.includes('/thumb/') ? u.replace(/\/\d+px-/, '/330px-') : wpThumb(u, 330)); }; i.src = s; });
function wpThumb(u, w) {
  if (u.includes('/thumb/')) return u.replace(/\/\d+px-/, '/' + w + 'px-');
  const m = u.match(/\/commons\/(\w\/\w\w\/)(.+)$/);
  return m ? 'https://upload.wikimedia.org/wikipedia/commons/thumb/' + m[1] + m[2] + '/' + w + 'px-' + m[2] : u;
}
PAGES.wallpaper = async (opts = {}) => {
  await wpxReady;
  const filt = opts.f || 'alle';
  const L2 = (de, en) => (EN_MODE ? en : de);
  const classic = PAINTINGS.map(([id, n, a]) => ({ type: 'img', id, n, a }));
  const extra = WPX.map(x => ({ type: 'img', n: L2(x.de, x.en), a: x.a, k: x.k || '', src: wpBig(x), thumb: wpThumb(x.u, 330) }));
  const grads = GRADIENTS.map(([n, a, b]) => ({ type: 'grad', n, a, b, light: n === 'Pergament' }));
  const FILTERS = [['alle', L2('Alle', 'All')], ['w', L2('Weihnachten', 'Christmas')], ['o', L2('Ostern', 'Easter')], ['m', L2('Maria', 'Mary')], ['jesus', L2('Leben Jesu', 'Life of Jesus')], ['bloch', 'Carl Bloch'], ['dore', L2('Altes & Neues Testament', 'Old & New Testament')], ['meister', L2('Alte Meister', 'Old masters')], ['farben', L2('Farben', 'Colors')]];
  const pick = 'wom'.includes(filt) ? extra.filter(x => x.k.includes(filt)) : filt === 'jesus' ? extra.filter(x => x.a === 'James Tissot') : filt === 'bloch' ? [...classic.filter(x => x.a === 'Carl Bloch'), ...extra.filter(x => x.a === 'Carl Bloch')]
    : filt === 'dore' ? extra.filter(x => x.a === 'Gustave Doré') : filt === 'meister' ? [...classic, ...extra].filter(x => !/Tissot|Bloch|Doré/.test(x.a)) : filt === 'farben' ? grads : [...classic, ...extra, ...grads];
  const total = classic.length + extra.length;
  $('#main').innerHTML = `<div class="page"><h1>${L2('Wallpaper', 'Wallpapers')}</h1>
    <p class="sub">${L2(`${total} echte Gemälde (gemeinfrei) und Farben – mit Vers des Tages als Hintergrundbild speichern.`, `${total} real paintings (public domain) and colors – save them with the verse of the day as your wallpaper.`)}</p>
    <div class="chips" style="margin:6px 0 14px">${FILTERS.map(([k, t]) => `<button class="chip ${k === filt ? 'on' : ''}" data-f="${k}">${t}</button>`).join('')}</div>
    <div class="wp-grid">${pick.map((x, i) => `<button class="wp" data-w="${i}" style="${x.type === 'grad' ? `background:linear-gradient(160deg,${x.a},${x.b})` : ''}">${x.type === 'img' ? `<img loading="lazy" decoding="async" alt="" ${x.thumb ? `src="${x.thumb}"` : ''} data-id="${x.id || ''}">` : ''}<span>${esc(x.n)}${x.type === 'img' ? `<small>${esc(x.a)}</small>` : ''}</span></button>`).join('')}</div>
    <p class="fine">${L2('Gemälde von James Tissot, Carl Bloch, Gustave Doré u. a. – gemeinfrei über Wikimedia Commons. Die neuen Gemälde brauchen Internet.', 'Paintings by James Tissot, Carl Bloch, Gustave Doré and others – public domain via Wikimedia Commons. The new paintings need an internet connection.')}</p></div>`;
  document.querySelectorAll('[data-f]').forEach(b => b.onclick = () => PAGES.wallpaper({ f: b.dataset.f }));
  // Erst der Fehler-Fall, dann die Adresse – sonst verschwinden Bilder, bevor sie geladen sind
  document.querySelectorAll('.wp img').forEach(im => im.onerror = () => { const b = im.closest('.wp'); if (b) { b.style.background = 'linear-gradient(160deg,#2A3554,#0E1220)'; b.classList.add('offline'); } im.style.display = 'none'; });
  // klassische Gemälde: aus der App oder aus dem Internet
  document.querySelectorAll('img[data-id]').forEach(async im => { if (im.dataset.id) im.src = await wpSmallId(im.dataset.id); });
  // Internet wieder da? Dann die fehlenden Vorschaubilder nachladen
  if (window.__wpOn) removeEventListener('online', window.__wpOn);
  addEventListener('online', window.__wpOn = () => document.querySelectorAll('.wp.offline img').forEach(im => { im.closest('.wp').classList.remove('offline'); im.style.display = ''; im.src = im.src; }));
  document.querySelectorAll('[data-w]').forEach(b => b.onclick = async () => {
    const x = pick[+b.dataset.w];
    if (x.type === 'img' && !x.src) x.src = await paintingSrc(x.id);
    wallpaperEditor(x);
  });
};

// v2.6 (Instanz A): mehr Kerzenfarben
(function () {
  const en = window.APP_LANG === 'en';
  [['rose', 'Rosé', 'Rosé', '#F5A9C0', 3], ['tuerkis', 'Türkis', 'Turquoise', '#5FD6D0', 5], ['silber', 'Silber', 'Silver', '#D6DAE2', 7], ['kupfer', 'Kupfer', 'Copper', '#E8A877', 8],
   ['himmel', 'Himmelblau', 'Sky blue', '#A9D4FF', 10], ['rubin', 'Rubin', 'Ruby', '#F0607E', 11], ['bernstein', 'Bernstein', 'Amber', '#FFB547', 13], ['perle', 'Perle', 'Pearl', '#EEE8F5', 14],
   ['smaragd', 'Smaragd', 'Emerald', '#3FD69A', 15], ['osterlicht', 'Osterlicht', 'Easter light', '#FFF2B0', 16], ['advent', 'Advent-Violett', 'Advent violet', '#9F86D9', 17], ['feuer', 'Pfingstfeuer', 'Pentecost fire', '#FF7A3D', 18]]
    .forEach(([k, de, e, c, l]) => { if (!CANDLES.some(x => x[0] === k)) CANDLES.push([k, en ? e : de, c, l]); });
})();

// v2.6 (Instanz A): englische Namen für die klassischen Kerzen und Gemälde
(function () {
  if (window.APP_LANG !== 'en') return;
  const cn = { gold: 'Gold', weiss: 'White', rot: 'Red', blau: 'Blue', gruen: 'Green', lila: 'Purple' };
  CANDLES.forEach(c => { if (cn[c[0]]) c[1] = cn[c[0]]; });
  const pn = { 'Bergpredigt': 'Sermon on the Mount', 'Verklärung': 'Transfiguration', 'Am Kreuz': 'At the cross', 'Grablegung': 'Burial', 'Auferstehung': 'Resurrection', 'Ölberg': 'Mount of Olives', 'Garten Gethsemane': 'Garden of Gethsemane' };
  PAINTINGS.forEach(p => { if (pn[p[1]]) p[1] = pn[p[1]]; });
})();
