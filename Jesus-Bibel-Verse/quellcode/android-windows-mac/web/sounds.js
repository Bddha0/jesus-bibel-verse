// Töne: Naturklänge als nahtlose Schleifen, Mischen, Schlaf-Timer und Wecker
'use strict';
const SND_PAD = .25;           // jede Datei hat vorn und hinten einen kleinen Rand derselben Schleife
const TN = { list: null, ctx: null, master: null, an: null, main: null, mix: null, id: store.get('toneLast', 'regen'), mixId: store.get('toneMix', ''), vol: store.get('toneVol', .8), mixVol: store.get('toneMixVol', .5), on: false, until: 0, cat: 'alle', fav: store.get('toneFav', []), buf: new Map() };
const WK0 = { on: false, h: 7, m: 0, days: [], tone: 'wecker' };
const WKR = Object.assign({}, WK0, store.get('wecker', {}));
const JSound = () => window.Capacitor?.Plugins?.JesusSound;
const tName = s => s ? (EN_MODE ? s.en : s.de) : '';
const tById = id => TN.list.sounds.find(s => s.id === id);
async function tones() { if (!TN.list) TN.list = await fetch('data/sounds.json').then(r => r.json()); return TN.list; }

const Tones = {
  audio() {
    if (!TN.ctx) {
      TN.ctx = new (window.AudioContext || window.webkitAudioContext)({ latencyHint: 'playback' });
      TN.master = TN.ctx.createGain(); TN.master.gain.value = 1; TN.fade = TN.ctx.createGain();
      TN.an = TN.ctx.createAnalyser(); TN.an.fftSize = 128; TN.an.smoothingTimeConstant = .82;
      TN.fade.connect(TN.master); TN.master.connect(TN.an); TN.an.connect(TN.ctx.destination);
    }
    if (TN.ctx.state === 'suspended') TN.ctx.resume();
    return TN.ctx;
  },
  async load(id) {
    if (TN.buf.has(id)) return TN.buf.get(id);
    const b = await fetch('data/sounds/' + id + '.m4a').then(r => { if (!r.ok) throw new Error('404'); return r.arrayBuffer(); }).then(a => TN.ctx.decodeAudioData(a));
    // Höchstens drei Töne im Speicher behalten
    TN.buf.set(id, b); for (const k of [...TN.buf.keys()]) if (TN.buf.size > 3 && k !== id && k !== TN.id && k !== TN.mixId) TN.buf.delete(k);
    return b;
  },
  stopSlot(k, sec = .6) { const o = TN[k]; if (!o) return; TN[k] = null; const n = TN.ctx.currentTime; o.g.gain.cancelScheduledValues(n); o.g.gain.setValueAtTime(o.g.gain.value, n); o.g.gain.linearRampToValueAtTime(0, n + sec); o.src.stop(n + sec + .05); },
  async slot(k, id, vol) {
    const c = this.audio(), tk = (TN[k + 'Tk'] = (TN[k + 'Tk'] || 0) + 1), b = await this.load(id); if (tk !== TN[k + 'Tk'] || !TN.on) return;
    this.stopSlot(k); const src = c.createBufferSource(), g = c.createGain(), s = tById(id);
    src.buffer = b; src.loop = true; src.loopStart = Math.min(SND_PAD * .5, b.duration * .1); src.loopEnd = Math.min(src.loopStart + s.len, b.duration);
    g.gain.setValueAtTime(0, c.currentTime); g.gain.linearRampToValueAtTime(vol, c.currentTime + .9); src.connect(g); g.connect(TN.fade); src.start(0, src.loopStart); TN[k] = { src, g, id };
  },
  async play(id) {
    await tones(); if (typeof Speech !== 'undefined' && Speech.audio && !Speech.audio.paused) { try { stopSpeak(); } catch {} }
    if (id) { TN.id = id; store.set('toneLast', id); } TN.on = true; if (archeGame && archeGame.calm) archeGame.calm(true); TN.shown = true; this.audio(); const n = TN.ctx.currentTime;
    if (!TN.until) { TN.fade.gain.cancelScheduledValues(n); TN.fade.gain.setValueAtTime(1, n); }
    toneUI();
    try { await this.slot('main', TN.id, TN.vol); if (TN.mixId && (!TN.mix || TN.mix.id !== TN.mixId)) await this.slot('mix', TN.mixId, TN.mixVol); }
    catch { TN.on = false; toast(L('Ton konnte nicht geladen werden', 'Sound could not be loaded')); }
    this.keep(); toneUI();
  },
  stop() { TN.on = false; if (archeGame && archeGame.calm) archeGame.calm(false); TN.until = 0; clearTimeout(TN.tm); this.stopSlot('main'); this.stopSlot('mix'); this.keep(); toneUI(); clearTimeout(TN.sus); TN.sus = setTimeout(() => { if (!TN.on && TN.ctx) TN.ctx.suspend(); }, 1500); },
  toggle() { TN.on ? this.stop() : this.play(); },
  step(d) { const l = TN.list.sounds.filter(s => TN.cat === 'alle' || (TN.cat === 'fav' ? TN.fav.includes(s.id) : s.cat === TN.cat)); const a = l.length ? l : TN.list.sounds, i = a.findIndex(s => s.id === TN.id); this.play(a[(i + d + a.length) % a.length].id); },
  setMix(id) { TN.mixId = id; store.set('toneMix', id); if (!id) { TN.mixTk = (TN.mixTk || 0) + 1; this.stopSlot('mix'); } else if (TN.on) this.slot('mix', id, TN.mixVol); toneUI(); },
  volume(k, v) { if (k === 'main') { TN.vol = v; store.set('toneVol', v); } else { TN.mixVol = v; store.set('toneMixVol', v); } const o = TN[k]; if (o) { const n = TN.ctx.currentTime; o.g.gain.cancelScheduledValues(n); o.g.gain.setTargetAtTime(v, n, .05); } },
  // Schlaf-Timer: Das Leiserwerden läuft im Ton selbst, also auch bei ausgeschaltetem Bildschirm
  timer(min) {
    clearTimeout(TN.tm); TN.until = min ? Date.now() + min * 60000 : 0; if (!TN.ctx) return toneUI(); const g = TN.fade.gain, n = TN.ctx.currentTime; g.cancelScheduledValues(n); g.setValueAtTime(1, n);
    if (min) { const e = n + min * 60; g.setValueAtTime(1, Math.max(n, e - 25)); g.linearRampToValueAtTime(0, e); TN.tm = setTimeout(() => this.stop(), min * 60000 + 300); if (JSound()) JSound().keep({ on: true, title: tName(tById(TN.id)), minutes: min }).catch(() => {}); } else this.keep();
    toneUI();
  },
  keep() { const s = TN.list && tById(TN.id); if (JSound()) JSound().keep({ on: TN.on, title: tName(s), minutes: TN.until ? Math.max(1, Math.ceil((TN.until - Date.now()) / 60000)) : 0 }).catch(() => {}); if (DESK && DESK.set) DESK.set('awake', TN.on || WKR.on); }
};

// ---------- Oberfläche ----------
const T_IC = { play: '<svg viewBox="0 0 24 24"><path d="M8 5.2v13.6a.8.8 0 0 0 1.2.7l11-6.8a.8.8 0 0 0 0-1.4l-11-6.8A.8.8 0 0 0 8 5.2z"/></svg>', pause: '<svg viewBox="0 0 24 24"><rect x="6.5" y="5" width="4" height="14" rx="1.2"/><rect x="13.5" y="5" width="4" height="14" rx="1.2"/></svg>', prev: '<svg viewBox="0 0 24 24"><path d="M6 5.5h2.2v13H6zM19 6.2v11.6a.8.8 0 0 1-1.2.7L9.4 12.700a.8.8 0 0 1 0-1.400l8.400-5.800a.8.8 0 0 1 1.200.700z"/></svg>', next: '<svg viewBox="0 0 24 24"><path d="M15.800 5.500H18v13h-2.200zM5 6.200v11.600a.8.8 0 0 0 1.200.700l8.400-5.800a.8.8 0 0 0 0-1.400L6.200 5.500A.8.8 0 0 0 5 6.200z"/></svg>' };
const leftText = () => { const s = Math.max(0, Math.round((TN.until - Date.now()) / 1000)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };
const wkTime = () => String(WKR.h).padStart(2, '0') + ':' + String(WKR.m).padStart(2, '0');
const WD = () => EN_MODE ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] : ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
function wkNext(from = new Date()) { for (let i = 0; i < 8; i++) { const d = new Date(from.getFullYear(), from.getMonth(), from.getDate() + i, WKR.h, WKR.m); if (d > from && (!WKR.days.length || WKR.days.includes((d.getDay() + 6) % 7))) return d; } return null; }
function wkText() { if (!WKR.on) return L('Aus', 'Off'); const n = wkNext(), h = n ? (n - Date.now()) / 36e5 : 0; return L(`Klingelt in ${Math.floor(h)} Std. ${Math.round(h % 1 * 60)} Min.`, `Rings in ${Math.floor(h)} h ${Math.round(h % 1 * 60)} min`); }

// Pflegespiel „Arche-Freunde“ (arche.js, dieselbe Datei wie auf dem iPhone)
let archeGame = null;
PAGES.tier = async () => {
  if (archeGame) { archeGame.destroy(); archeGame = null; }
  $('#main').innerHTML = '<div class="page" style="animation:none"><div id="arche"></div></div>';
  archeGame = Arche.mount($('#arche'), { lang: EN_MODE ? 'en' : 'de', light: S.theme === 'light', load: () => store.get('arche', null), save: s => store.set('arche', s), win: n => Game.win(n), calm: TN.on, haptic: () => { if (navigator.vibrate && window.Capacitor) navigator.vibrate(12); } });
};

PAGES.toene = async () => {
  await tones(); const cats = [{ id: 'alle', de: 'Alle', en: 'All' }, { id: 'fav', de: '♥ Favoriten', en: '♥ Favorites' }, ...TN.list.cats];
  $('#main').innerHTML = `<div class="page toene"><button class="btn small ghost back-btn" id="back">‹ ${L('Mehr', 'More')}</button><h1>${L('Töne', 'Sounds')}</h1><p class="sub">${L('Zum Einschlafen, Beten und Ruhigwerden. Läuft endlos und offline.', 'For falling asleep, praying and calming down. Plays endlessly, offline.')}</p>
    <div class="tn-hero"><canvas class="tn-cv" id="tnCv"></canvas><div class="tn-shade"></div><canvas class="tn-bars" id="tnBars"></canvas>
      <button class="tn-heart" id="tnFav" aria-label="${L('Favorit', 'Favorite')}">♥</button>
      <div class="tn-info"><div class="tn-t"><b id="tnName"></b><small id="tnSub"></small></div>
        <div class="tn-ctl"><button id="tnPrev" aria-label="${L('Zurück', 'Previous')}">${T_IC.prev}</button><button id="tnPlay" class="tn-play"></button><button id="tnNext" aria-label="${L('Weiter', 'Next')}">${T_IC.next}</button></div></div></div>
    <div class="card tn-set">
      <label class="tn-row"><span>🔊</span><input type="range" id="tnVol" min="0" max="1" step=".02" value="${TN.vol}" aria-label="${L('Lautstärke', 'Volume')}"></label>
      <div class="tn-quick"><button class="chip" id="tnTimer"></button><button class="chip" id="tnMix"></button><button class="chip" id="tnWk"></button></div></div>
    <div class="tn-cats">${cats.map(c => `<button class="chip ${TN.cat === c.id ? 'on' : ''}" data-tc="${c.id}">${tName(c)}</button>`).join('')}</div>
    <div class="tn-grid" id="tnGrid"></div></div>`;
  $('#back').onclick = () => go('mehr');
  const grid = () => { const l = TN.list.sounds.filter(s => TN.cat === 'alle' || (TN.cat === 'fav' ? TN.fav.includes(s.id) : s.cat === TN.cat));
    $('#tnGrid').innerHTML = l.length ? l.map(s => `<button class="tn-card" data-tone="${s.id}"><span class="tn-pic"><canvas width="240" height="240"></canvas><i>${T_IC.play}</i></span><b>${tName(s)}</b><small>${EN_MODE ? s.sen : s.sde}</small></button>`).join('') : `<p class="muted">${L('Tippe beim Abspielen auf ♥, dann liegt dein Ton hier.', 'Tap ♥ while playing and your sound will appear here.')}</p>`;
    document.querySelectorAll('#tnGrid [data-tone]').forEach(b => { Scene.draw(b.querySelector('canvas'), tById(b.dataset.tone), 3.7); b.onclick = () => { if (TN.on && TN.id === b.dataset.tone) Tones.stop(); else { Tones.play(b.dataset.tone); if (!wide()) $('#main').scrollTo({ top: 0, behavior: 'smooth' }); } }; }); toneUI(); };
  document.querySelectorAll('[data-tc]').forEach(b => b.onclick = () => { TN.cat = b.dataset.tc; document.querySelectorAll('[data-tc]').forEach(x => x.classList.toggle('on', x === b)); grid(); });
  $('#tnCv').parentElement.addEventListener('click', e => { if (!e.target.closest('button')) openTonePlayer(); }); $('#tnPlay').onclick = () => Tones.toggle(); $('#tnPrev').onclick = () => Tones.step(-1); $('#tnNext').onclick = () => Tones.step(1);
  $('#tnVol').oninput = e => Tones.volume('main', +e.target.value);
  $('#tnFav').onclick = () => { TN.fav = TN.fav.includes(TN.id) ? TN.fav.filter(x => x !== TN.id) : [...TN.fav, TN.id]; store.set('toneFav', TN.fav); if (TN.cat === 'fav') grid(); else toneUI(); };
  $('#tnTimer').onclick = timerSheet; $('#tnMix').onclick = mixSheet; $('#tnWk').onclick = weckerSheet; grid(); animate();
};
function timerSheet() {
  sheet(`<h1 style="margin-top:0">🌙 ${L('Schlaf-Timer', 'Sleep timer')}</h1><p class="sub">${L('Der Ton wird am Ende langsam leiser und geht aus.', 'The sound fades out gently at the end.')}</p><div class="tn-opts">${[0, 15, 30, 45, 60, 90, 120, 240].map(m => `<button class="chip ${!m && !TN.until ? 'on' : ''}" data-min="${m}">${!m ? L('Aus', 'Off') : m < 60 ? m + ' min' : m === 90 ? L('1,5 Std.', '1.5 h') : m / 60 + L(' Std.', ' h')}</button>`).join('')}</div>`);
  document.querySelectorAll('[data-min]').forEach(b => b.onclick = async () => { closeSheet(); if (+b.dataset.min && !TN.on) await Tones.play(); Tones.timer(+b.dataset.min); });
}
function mixSheet() {
  sheet(`<h1 style="margin-top:0">🎚 ${L('Dazu mischen', 'Mix in')}</h1><p class="sub">${L('Lege einen zweiten Ton darunter, zum Beispiel Regen zum Kaminfeuer.', 'Add a second sound, for example rain to the fireplace.')}</p>
    <label class="tn-row"><span>🔉</span><input type="range" id="mxVol" min="0" max="1" step=".02" value="${TN.mixVol}" aria-label="${L('Lautstärke', 'Volume')}"></label>
    <div class="tn-opts"><button class="chip ${TN.mixId ? '' : 'on'}" data-mx="">${L('Nichts', 'Nothing')}</button>${TN.list.sounds.filter(s => s.id !== TN.id).map(s => `<button class="chip ${TN.mixId === s.id ? 'on' : ''}" data-mx="${s.id}">${tName(s)}</button>`).join('')}</div>`);
  $('#mxVol').oninput = e => Tones.volume('mix', +e.target.value);
  document.querySelectorAll('[data-mx]').forEach(b => b.onclick = () => { document.querySelectorAll('[data-mx]').forEach(x => x.classList.toggle('on', x === b)); Tones.setMix(b.dataset.mx); if (b.dataset.mx && !TN.on) Tones.play(); });
}
function weckerSheet() {
  const opts = [{ id: 'wecker', de: 'Sanfte Glocken', en: 'Soft bells' }, ...TN.list.sounds.filter(s => ['voegel', 'meer', 'bach', 'regen', 'kamin'].includes(s.id))];
  sheet(`<h1 style="margin-top:0">⏰ ${L('Wecker', 'Alarm')}</h1><p class="sub">${L('Beginnt leise und wird langsam lauter.', 'Starts quietly and gets louder slowly.')}</p>
    <div class="set-row"><input type="time" id="wkT" class="wk-time" value="${wkTime()}" aria-label="${L('Uhrzeit', 'Time')}">${sw('wkOn', WKR.on)}</div><p class="gold" id="wkTxt" style="margin:4px 2px 14px;font-weight:600"></p>
    <div class="lbl">${L('Wiederholen', 'Repeat')}</div><div class="wk-days">${WD().map((d, i) => `<button class="chip ${WKR.days.includes(i) ? 'on' : ''}" data-wd="${i}">${d}</button>`).join('')}</div>
    <div class="lbl" style="margin-top:14px">${L('Weckton', 'Alarm sound')}</div><div class="tn-opts">${opts.map(o => `<button class="chip ${WKR.tone === o.id ? 'on' : ''}" data-wt="${o.id}">${tName(o)}</button>`).join('')}</div>
    <p class="fine">${JSound() ? L('Klingelt auch bei geschlossener App und ausgeschaltetem Bildschirm.', 'Rings even when the app is closed and the screen is off.') : L('Am Computer klingelt der Wecker nur, solange er an ist und nicht schläft. Du kannst das Fenster schließen, die App bleibt dann unten rechts neben der Uhr.', 'On a computer the alarm only rings while it is switched on and awake. You can close the window; the app stays next to the clock.')}</p>`);
  const save = async () => { store.set('wecker', WKR); $('#wkTxt') && ($('#wkTxt').textContent = wkText()); Tones.keep(); if (DESK && DESK.set) DESK.set('alarm', WKR.on);
    if (JSound()) { try { const r = await JSound().alarm({ on: WKR.on, hour: WKR.h, minute: WKR.m, days: WKR.days.join(','), tone: WKR.tone, en: EN_MODE }); if (r && r.ok === false) toast(L('Bitte erlaube Wecker und Mitteilungen in den Einstellungen.', 'Please allow alarms and notifications in the settings.')); } catch {} } toneUI(); };
  $('#wkTxt').textContent = wkText();
  $('#wkT').onchange = e => { const [h, m] = e.target.value.split(':').map(Number); if (isNaN(h)) return; WKR.h = h; WKR.m = m; if (!WKR.on) { WKR.on = true; $('#wkOn').classList.add('on'); } save(); };
  $('#wkOn').onclick = () => { WKR.on = !WKR.on; $('#wkOn').classList.toggle('on', WKR.on); save(); };
  document.querySelectorAll('[data-wd]').forEach(b => b.onclick = () => { const i = +b.dataset.wd; WKR.days = WKR.days.includes(i) ? WKR.days.filter(x => x !== i) : [...WKR.days, i].sort(); b.classList.toggle('on'); save(); });
  document.querySelectorAll('[data-wt]').forEach(b => b.onclick = () => { WKR.tone = b.dataset.wt; document.querySelectorAll('[data-wt]').forEach(x => x.classList.toggle('on', x === b)); save(); });
}
function toneUI() {
  if (!TN.list) return; const s = tById(TN.id) || TN.list.sounds[0], onPage = tab === 'toene' && $('#tnPlay');
  if (onPage) { $('#tnName').textContent = tName(s); $('#tnSub').textContent = (EN_MODE ? s.sen : s.sde) + (TN.mixId ? ' · + ' + tName(tById(TN.mixId)) : ''); $('#tnPlay').innerHTML = TN.on ? T_IC.pause : T_IC.play; $('#tnPlay').setAttribute('aria-label', TN.on ? L('Pause', 'Pause') : L('Abspielen', 'Play'));
    $('#tnFav').classList.toggle('on', TN.fav.includes(TN.id)); $('#tnTimer').textContent = '🌙 ' + (TN.until ? leftText() : L('Schlaf-Timer', 'Sleep timer')); $('#tnTimer').classList.toggle('on', !!TN.until); $('#tnMix').textContent = '🎚 ' + (TN.mixId ? tName(tById(TN.mixId)) : L('Dazu mischen', 'Mix in')); $('#tnMix').classList.toggle('on', !!TN.mixId); $('#tnWk').textContent = '⏰ ' + (WKR.on ? wkTime() : L('Wecker', 'Alarm')); $('#tnWk').classList.toggle('on', WKR.on);
    document.querySelectorAll('#tnGrid [data-tone]').forEach(b => { const me = b.dataset.tone === TN.id; b.classList.toggle('on', me && TN.on); b.querySelector('i').innerHTML = me && TN.on ? T_IC.pause : T_IC.play; }); }
  const F = $('#tnFull'); if (F) { F.querySelector('.f-n').textContent = tName(s); F.querySelector('.f-s').textContent = (EN_MODE ? s.sen : s.sde) + (TN.mixId ? ' · + ' + tName(tById(TN.mixId)) : ''); F.querySelector('.tn-play').innerHTML = TN.on ? T_IC.pause : T_IC.play; F.querySelector('.tn-heart').classList.toggle('on', TN.fav.includes(TN.id));
    const q = F.querySelectorAll('.tn-quick button'); q[0].textContent = '🌙 ' + (TN.until ? leftText() : L('Schlaf-Timer', 'Sleep timer')); q[1].textContent = '🎚 ' + (TN.mixId ? tName(tById(TN.mixId)) : L('Dazu mischen', 'Mix in')); q[2].textContent = '⏰ ' + (WKR.on ? wkTime() : L('Wecker', 'Alarm')); }
  // Kleiner Player auf allen anderen Seiten: bleibt auch bei Pause offen, Antippen macht ihn groß
  let m = $('#tnMini'); const show = !!TN.shown && !onPage && !F; document.documentElement.classList.toggle('mini-on', show);
  if (show && !m) { m = document.createElement('div'); m.id = 'tnMini'; m.innerHTML = `<canvas width="88" height="88"></canvas><button class="mi-t"><b></b><small></small></button><button class="mi-p"></button><button class="mi-x" aria-label="${L('Schließen', 'Close')}">✕</button>`; document.body.appendChild(m); m.querySelector('.mi-t').onclick = m.querySelector('canvas').onclick = () => { if (!$('#sheet').hidden) closeSheet(); openTonePlayer(); }; m.querySelector('.mi-p').onclick = () => Tones.toggle(); m.querySelector('.mi-x').onclick = () => { TN.shown = false; if (TN.on) Tones.stop(); else toneUI(); }; }
  if (m) { m.hidden = !show; if (show) { m.querySelector('b').textContent = tName(s); m.querySelector('small').textContent = !TN.on ? L('Pausiert', 'Paused') : TN.until ? '🌙 ' + leftText() : L('Endlosschleife', 'Endless loop'); m.querySelector('.mi-p').innerHTML = TN.on ? T_IC.pause : T_IC.play; m.querySelector('.mi-p').setAttribute('aria-label', TN.on ? 'Pause' : L('Abspielen', 'Play')); if (m.dataset.id !== s.id) { m.dataset.id = s.id; Scene.draw(m.querySelector('canvas'), s, 3.7); } } }
}
// ---------- Großer Player über den ganzen Bildschirm ----------
function openTonePlayer() {
  if ($('#tnFull')) return; const d = document.createElement('div'); d.id = 'tnFull';
  d.innerHTML = `<canvas class="tn-cv"></canvas><div class="tn-shade"></div><canvas class="tn-bars"></canvas>
    <div class="f-top"><button class="f-x" aria-label="${L('Verkleinern', 'Minimize')}"><svg viewBox="0 0 24 24"><path d="M5 9l7 7 7-7" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg></button><button class="tn-heart" aria-label="${L('Favorit', 'Favorite')}">♥</button></div>
    <div class="f-in"><b class="f-n"></b><small class="f-s"></small><div class="tn-ctl"><button aria-label="${L('Zurück', 'Previous')}">${T_IC.prev}</button><button class="tn-play"></button><button aria-label="${L('Weiter', 'Next')}">${T_IC.next}</button></div>
      <label class="tn-row"><span>🔊</span><input type="range" min="0" max="1" step=".02" value="${TN.vol}" aria-label="${L('Lautstärke', 'Volume')}"></label><div class="tn-quick"><button class="chip"></button><button class="chip"></button><button class="chip"></button></div></div>`;
  document.body.appendChild(d); document.documentElement.classList.add('tone-full'); const c = d.querySelectorAll('.tn-ctl button'), q = d.querySelectorAll('.tn-quick button');
  d.querySelector('.f-x').onclick = closeTonePlayer; c[0].onclick = () => Tones.step(-1); c[1].onclick = () => Tones.toggle(); c[2].onclick = () => Tones.step(1); q[0].onclick = timerSheet; q[1].onclick = mixSheet; q[2].onclick = weckerSheet;
  d.querySelector('input').oninput = e => { Tones.volume('main', +e.target.value); const v = $('#tnVol'); if (v) v.value = e.target.value; };
  d.querySelector('.tn-heart').onclick = () => { TN.fav = TN.fav.includes(TN.id) ? TN.fav.filter(x => x !== TN.id) : [...TN.fav, TN.id]; store.set('toneFav', TN.fav); toneUI(); };
  let y0 = null; d.addEventListener('pointerdown', e => { y0 = e.target.closest('button, input') ? null : e.clientY; }); d.addEventListener('pointerup', e => { if (y0 !== null && e.clientY - y0 > 90) closeTonePlayer(); y0 = null; });
  toneUI(); animate();
}
function closeTonePlayer() { const d = $('#tnFull'); if (d) d.remove(); document.documentElement.classList.remove('tone-full'); toneUI(); if (tab === 'toene') animate(); }
// Zeichnet höchstens 30 Bilder pro Sekunde, nur wenn die Seite sichtbar ist und etwas spielt
let aniOn = false, aniLast = 0, aniT = 5;
function animate() {
  if (aniOn) return; aniOn = true; const bins = new Uint8Array(64), calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const f = now => { const full = $('#tnFull'), cv = full ? full.querySelector('.tn-cv') : $('#tnCv'); if (!cv || document.hidden) { aniOn = false; return; } requestAnimationFrame(f); if (now - aniLast < 32) return; const dt = Math.min(.1, (now - aniLast) / 1000); aniLast = now;
    const r = Math.min(1.5, devicePixelRatio || 1), W = Math.round(cv.clientWidth * r), H = Math.round(cv.clientHeight * r), size = cv.width !== W || cv.height !== H; if (size) { cv.width = W; cv.height = H; }
    const top = !full && $('#main').scrollTop > cv.offsetTop + cv.clientHeight + 60; if (top) return;
    if (TN.on && !calm) aniT += dt; if (TN.on || size || cv.dataset.id !== TN.id) { cv.dataset.id = TN.id; Scene.draw(cv, tById(TN.id) || TN.list.sounds[0], aniT); }
    const b = full ? full.querySelector('.tn-bars') : $('#tnBars'); if (b.width !== W) { b.width = W; b.height = Math.round(b.clientHeight * r); } const c = b.getContext('2d'); c.clearRect(0, 0, b.width, b.height); if (!TN.on || !TN.an) return; TN.an.getByteFrequencyData(bins); const n = 40, g = b.width / n; c.fillStyle = 'rgba(255,255,255,.55)';
    for (let i = 0; i < n; i++) { const k = Math.abs(i - (n - 1) / 2) / (n / 2), v = bins[Math.floor(Math.pow(k, 1.4) * 34) + 1] / 255 * (1 - k * .35), h = Math.max(2, v * v * b.height); c.fillRect(i * g + g * .22, b.height - h, g * .56, h); } };
  requestAnimationFrame(f);
}
document.addEventListener('visibilitychange', () => { if (!document.hidden && (tab === 'toene' || $('#tnFull'))) animate(); });
setInterval(() => { if (TN.until && !document.hidden) toneUI(); }, 1000);

// ---------- Wecker am Computer (Android klingelt über das System) ----------
let wkLast = '', wkAudio = null;
function wkRing(native) {
  if ($('#wkScreen')) return; const was = TN.on; if (was) Tones.stop(); if (DESK && DESK.win) DESK.win('front');
  if (!native) { wkAudio = new Audio('data/sounds/' + WKR.tone + '.m4a'); wkAudio.loop = true; wkAudio.volume = .06; wkAudio.play().catch(() => {}); }
  const up = setInterval(() => { if (!wkAudio) return clearInterval(up); wkAudio.volume = Math.min(1, wkAudio.volume + .02); }, 900);
  const d = document.createElement('div'); d.id = 'wkScreen'; d.innerHTML = `<canvas></canvas><div><small>${L('Guten Morgen', 'Good morning')}</small><b>${wkTime()}</b><p id="wkV"></p><button class="btn full" id="wkOff">${L('Aufstehen', 'Get up')}</button><button class="btn ghost full" id="wkSnz">${L('Noch 9 Minuten', '9 more minutes')}</button></div>`; document.body.appendChild(d);
  const cv = d.querySelector('canvas'); cv.width = innerWidth; cv.height = innerHeight; tones().then(() => Scene.draw(cv, tById('voegel'), 4)); dailyVerse().then(v => { const p = $('#wkV'); if (p) p.textContent = `„${v.text}“ ${v.ref}`; }).catch(() => {});
  const end = () => { clearInterval(up); clearTimeout(auto); if (wkAudio) { wkAudio.pause(); wkAudio = null; } d.remove(); }, auto = setTimeout(end, 20 * 60000);
  $('#wkOff').onclick = () => { end(); if (native) { JSound().ring({ action: 'off' }).catch(() => {}); return; } if (!WKR.days.length) { WKR.on = false; store.set('wecker', WKR); if (DESK && DESK.set) DESK.set('alarm', false); } Tones.keep(); toneUI(); };
  $('#wkSnz').onclick = () => { end(); if (native) JSound().ring({ action: 'snooze' }).catch(() => {}); else TN.snooze = Date.now() + 9 * 60000; toast(L('Ich wecke dich in 9 Minuten', 'I will wake you in 9 minutes')); };
}
if (!window.Capacitor) setInterval(() => {
  const n = new Date(); if (TN.snooze && Date.now() >= TN.snooze) { TN.snooze = 0; return wkRing(); }
  if (!WKR.on || n.getHours() !== WKR.h || n.getMinutes() !== WKR.m || (WKR.days.length && !WKR.days.includes((n.getDay() + 6) % 7))) return; const k = n.toDateString() + wkTime(); if (k === wkLast) return; wkLast = k; wkRing();
}, 5000);
document.addEventListener('DOMContentLoaded', () => { setTimeout(() => { if (DESK && DESK.set && WKR.on) { DESK.set('alarm', true); DESK.set('awake', true); }
  const J = JSound(); if (J && J.addListener) { J.addListener('stop', () => Tones.stop()); J.addListener('alarmOff', () => { WKR.on = false; store.set('wecker', WKR); toneUI(); }); const look = () => J.state().then(r => { if (!r) return; if (r.on === false && WKR.on) { WKR.on = false; store.set('wecker', WKR); toneUI(); } if (r.ringing) wkRing(true); else if ($('#wkScreen')) $('#wkScreen').remove(); }).catch(() => {}); look(); document.addEventListener('visibilitychange', () => { if (!document.hidden) look(); }); } }, 1200); });
// Sprüche, Wallpaper und Bibel-KI liegen unter „Mehr“ und bekommen dort einen Zurück-Knopf
for (const k of ['sprueche', 'wallpaper', 'ki']) { const f = PAGES[k]; PAGES[k] = async (...a) => { await f(...a); const p = $('#main .page'); if (tab !== k || !p || $('#main #back')) return; const b = document.createElement('button'), prev = navHist[navHist.length - 1]; b.className = 'btn small ghost'; b.id = 'back'; b.textContent = '‹ ' + L('Mehr', 'More'); b.onclick = () => go('mehr'); if (prev) { b.dataset.root = '1'; const n = TABS.find(x => x[0] === prev); if (n) b.textContent = '‹ ' + n[1]; } p.prepend(b); }; }
const _goTone = go; go = function (t, ...a) { const r = _goTone(t, ...a); toneUI(); return r; };
