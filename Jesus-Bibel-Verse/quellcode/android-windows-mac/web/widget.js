'use strict';
const q = new URLSearchParams(location.search), kind = q.get('k') || 'verse', id = q.get('id') || kind;
const get = (k, d) => { try { const v = localStorage.getItem('jbv.' + k); return v === null ? d : JSON.parse(v); } catch { return d; } };
const styles = () => get('wstyle', {});
let lastDay = '';
const weatherNow = () => { const c = get('wcity', null), d = get('wdata', null); return c && d && d.lat === c.lat && d.lon === c.lon ? d : c; };
function draw() {
  const p = get('wpay', null), w = document.getElementById('w');
  if (!p) { w.innerHTML = ''; return; }
  p.pic = get('wpic', null) || p.pic; if (kind === 'weather') p.w = weatherNow(); if (kind === 'candle') p.candles = get('candles', p.candles || 0);
  WDG.mount(w, kind, p, styles()[kind] || get('wstyleAll', 'nacht')); lastDay = WDG.key(new Date());
  document.title = WDG.kinds[kind][p.lang === 'en' ? 1 : 0];
  const T = p.lang === 'en' ? ['Color', 'Pin: always stays in front', 'Open the app', 'Remove widget'] : ['Farbe', 'Anheften: bleibt immer im Vordergrund', 'App öffnen', 'Widget entfernen'];
  document.querySelectorAll('#b button').forEach((b, i) => { b.title = T[i]; b.setAttribute('aria-label', T[i]); });
}
document.getElementById('b').onclick = e => {
  const a = e.target.dataset.a; if (!a) return;
  if (a === 'style') { const ks = Object.keys(WDG.styles), s = styles(), cur = s[kind] || get('wstyleAll', 'nacht'); s[kind] = ks[(ks.indexOf(cur) + 1) % ks.length]; localStorage.setItem('jbv.wstyle', JSON.stringify(s)); draw(); }
  else if (a === 'pin') window.desktop.wdg('pin', id).then(showPin);
  else if (a === 'open') window.desktop.wdg('open', WDG.kinds[kind][3]);
  else if (a === 'close') window.desktop.wdg('close', id);
};
// Stecknadel: golden und immer sichtbar, solange das Widget vorne bleibt
function showPin(on) { document.querySelector('[data-a="pin"]').classList.toggle('on', !!on); document.body.classList.toggle('pinned', !!on); }
window.desktop.wdg('pinned', id).then(showPin);
// Licht der Welt: jede Berührung zündet eine Kerze an, der Zähler gilt auch in der App
document.getElementById('w').addEventListener('click', e => { const f = e.target.closest('[data-flame]'); if (!f) return; localStorage.setItem('jbv.candles', JSON.stringify(get('candles', 0) + 1)); draw(); const n = document.querySelector('[data-flame]'); if (n && n.animate) n.animate([{ transform: 'scale(.86)' }, { transform: 'scale(1.12)' }, { transform: 'scale(1)' }], { duration: 220 }); });
document.getElementById('w').ondblclick = e => e.target.closest('[data-flame]') ? 0 : window.desktop.wdg('open', WDG.kinds[kind][3]);
window.addEventListener('storage', draw);
// Sicherheitsnetz: nach dem Aufwachen des PCs und alle fünf Minuten neu lesen
window.addEventListener('focus', draw); document.addEventListener('visibilitychange', draw); setInterval(draw, 5 * 60000);
setInterval(() => { if (WDG.key(new Date()) !== lastDay) draw(); }, 60000);
// Wetter holt sich das Widget selbst – so stimmt es auch, wenn das große Fenster zu ist
if (kind === 'weather') { const load = async () => { const c = get('wcity', null); if (!c) return; try { const o = get('wdata', null), n = await WDG.loadWeather(c, o); if (n && (!o || n.at !== o.at)) localStorage.setItem('jbv.wdata', JSON.stringify(n)); draw(); } catch { } }; load(); setInterval(load, 10 * 60000); window.addEventListener('online', load); window.addEventListener('storage', e => { if (e.key === 'jbv.wcity') load(); }); }
// Die Schrift kommt erst nach dem ersten Zeichnen an – dann noch einmal messen, sonst wird Text abgeschnitten
if (document.fonts) document.fonts.addEventListener('loadingdone', () => draw());
// Neue Größe → neuer Aufbau
let rz; window.addEventListener('resize', () => { clearTimeout(rz); rz = setTimeout(draw, 40); });
// Uhr: genau zur vollen Minute weiterstellen
if (kind === 'clock') { const tick = () => { const c = document.querySelector('[data-clock]'), p = get('wpay', null), n = new Date(); if (c) c.textContent = WDG.time(n, p && p.lang === 'en'); setTimeout(tick, 60000 - (n.getSeconds() * 1000 + n.getMilliseconds()) + 30); }; tick(); }
draw();
