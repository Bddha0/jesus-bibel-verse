/* Widgets: gemeinsame Darstellung für Vorschau (App) und Desktop-Widgets (Windows/Mac). Android und iPhone zeichnen dieselben Inhalte selbst. */
'use strict';
const WDG = {
  // Stil: [oben, unten, Akzent, Text]
  styles: {
    nacht: ['#2A3554', '#151B2A', '#E6BE85', '#FFFFFF', 'Nacht', 'Night'], gold: ['#5A4527', '#211A12', '#F6D49C', '#FFFFFF', 'Gold', 'Gold'], salbei: ['#3B5A50', '#16221F', '#BFDCCB', '#FFFFFF', 'Salbei', 'Sage'],
    lavendel: ['#4A3F6E', '#1B1729', '#D6CBF3', '#FFFFFF', 'Lavendel', 'Lavender'], rose: ['#6E3A48', '#2A161C', '#F2C3CF', '#FFFFFF', 'Rosé', 'Rosé'], ozean: ['#1F4E6B', '#0C1C28', '#9FD6F2', '#FFFFFF', 'Ozean', 'Ocean'],
    morgen: ['#C9774A', '#4A2346', '#FFE0A8', '#FFFFFF', 'Morgenrot', 'Dawn'], schwarz: ['#1A1A1A', '#000000', '#D4AF37', '#FFFFFF', 'Schwarz & Gold', 'Black & gold'], graphit: ['#4A4D52', '#1C1D20', '#D5D8DD', '#FFFFFF', 'Graphit', 'Graphite'],
    hell: ['#FBF6EA', '#EADFC8', '#8A5F1E', '#2A2216', 'Pergament', 'Parchment'], weiss: ['#FFFFFF', '#F1F1F4', '#6B5A3A', '#1E1E22', 'Weiß', 'White'], himmel: ['#DCEBF8', '#B9D3EA', '#1F5F8F', '#14283A', 'Himmel', 'Sky']
  },
  kinds: {
    clock: ['Uhr mit Vers', 'Clock with verse', '🕰', 'heute'], day: ['Tagesblatt', 'Day', '📆', 'kalender'],
    verse: ['Vers des Tages', 'Verse of the day', '✝', 'heute'], calendar: ['Kalender', 'Calendar', '📅', 'kalender'], tasks: ['Aufgaben', 'Tasks', '✅', 'wachsen'], rank: ['Mein Rang', 'My rank', '⛰', 'wachsen'],
    saying: ['Spruch des Tages', 'Quote of the day', '❝', 'sprueche'], fav: ['Lieblingsspruch', 'Favorite quote', '♥', 'sprueche'], bible: ['Weiterlesen', 'Keep reading', '📖', 'bibel'], picture: ['Bild', 'Picture', '🖼', 'wallpaper']
  },
  esc: s => String(s == null ? '' : s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])),
  key: d => d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'),
  day(p, d = new Date()) {
    const k = this.key(d), hit = p.days.find(x => x.d === k); if (hit) return hit;
    return p.days[Math.floor(d.getTime() / 864e5) % p.days.length];
  },
  week(d) { const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate())); t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7)); return Math.ceil(((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 864e5 + 1) / 7); },
  kw(d, en) { return (en ? 'Week ' : 'KW ') + this.week(d); },
  /** Heute (Name und woran wir denken) und die nächsten Feste */
  agenda(p, now, z) {
    const en = p.lang === 'en', k = this.key(now), ci = p.ci || {}, next = [], d = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    for (let i = 1; i < 130 && next.length < 6; i++) { d.setDate(d.getDate() + 1); const n = p.cal[this.key(d)]; if (n) next.push([i === 1 ? (en ? 'Tomorrow' : 'Morgen') : i === 2 ? (en ? 'In 2 days' : 'Übermorgen') : d.toLocaleDateString(en ? 'en-US' : 'de-DE', en ? { month: 'short', day: 'numeric' } : { day: 'numeric', month: 'numeric' }), n, ci[this.key(d)] || '', i]); }
    return { t: p.cal[k] || (next[0] && next[0][3] === 1 ? '' : z) || z, e: !!p.cal[k], why: ci[k] || '', next };
  },
  agendaHtml(a, n = 1, more) { const e = this.esc; return `<div class="wg-ag"><b class="wg-a">${e(a.t)}</b>${a.why ? `<p>${e(a.why)}</p>` : ''}${a.next.slice(0, n).map((x, i) => `<div class="wg-nx"><span>${e(x[0])}:</span> <b>${e(x[1])}</b></div>${more && !i && x[2] ? `<p class="wg-dim">${e(x[2])}</p>` : ''}`).join('')}</div>`; },
  grid(p, now, weeks, gw = 260, gh = 170) {
    const en = p.lang === 'en', y = now.getFullYear(), m = now.getMonth(), pad = (new Date(y, m, 1).getDay() + 6) % 7, n = new Date(y, m + 1, 0).getDate(), cur = this.week(now), rows = Math.ceil((pad + n) / 7);
    let c = (weeks ? `<i class="wg-kw">${en ? 'Wk' : 'KW'}</i>` : '') + (en ? 'M T W T F S S' : 'M D M D F S S').split(' ').map(x => `<i>${x}</i>`).join('');
    for (let r = 0; r < rows; r++) {
      if (weeks) { const w = this.week(new Date(y, m, r * 7 - pad + 1)); c += `<i class="wg-kw ${w === cur ? 'on' : ''}">${w}</i>`; }
      for (let q = 0; q < 7; q++) { const d = r * 7 + q - pad + 1; c += d < 1 || d > n ? '<b></b>' : `<b class="${d === now.getDate() ? 't' : ''} ${p.cal[this.key(new Date(y, m, d))] ? 'e' : ''}"><u>${d}</u></b>`; }
    }
    return `<div class="wg-cal ${weeks ? 'kw' : ''}" style="grid-template-rows:repeat(${rows + 1},1fr);font-size:${Math.max(11.5, Math.min(24, gh / (rows + 1) * .56, gw / (weeks ? 7.85 : 7) * .5)).toFixed(1)}px">${c}</div>`;
  },
  /** w/h: Größe in Pixeln – danach richtet sich der Aufbau (nicht nur die Schriftgröße). */
  html(kind, p, styleId, now = new Date(), w = 300, h = 194) {
    const e = this.esc, en = p.lang === 'en', st = this.styles[styleId] || this.styles.nacht, D = this.day(p, now), K = this.kinds[kind] || this.kinds.verse, lo = en ? 'en-US' : 'de-DE';
    const F = o => now.toLocaleDateString(lo, o), num = now.getDate(), kw = this.kw(now, en), title = t => `<div class="wg-eye">${t}</div>`, name = K[en ? 1 : 0];
    const text = (t, r) => `${title(e(name))}<div class="wg-text" data-fit><span>${e(t)}</span></div>${r ? `<div class="wg-ref">${e(r)}</div>` : ''}`;
    let b = '', cls = '';
    if (kind === 'verse') b = text(D.v[0], D.v[1]);
    else if (kind === 'saying') b = text(D.s[0], D.s[1]);
    else if (kind === 'fav') b = p.fav ? text(p.fav[0], p.fav[1]) : text(en ? 'Tap the heart on a quote – it will appear here.' : 'Tippe bei einem Spruch auf das Herz – dann steht er hier.', '');
    else if (kind === 'bible') b = `${title(e(name))}<div class="wg-big">${e(p.bible[0])}</div><div class="wg-read">${e(p.bible[1])}</div>`;
    else if (kind === 'rank') b = `${title(e((en ? 'Rank ' : 'Rang ') + p.rank.l + (en ? ' of ' : ' von ') + p.rank.of))}<div class="wg-big">${e(p.rank.n)}</div>${h >= 150 ? `<div class="wg-sub">${e(p.rank.d)}</div>` : ''}
      <div style="flex:1"></div><div class="wg-bar"><i style="width:${p.rank.p}%"></i></div><div class="wg-row"><span>🌱 ${p.rank.xp}</span><span>🔥 ${p.rank.s}</span></div>`;
    else if (kind === 'tasks') { const done = (p.done && p.done[this.key(now)]) || []; b = `<div class="wg-row wg-top">${title(en ? 'Today’s tasks' : w < 230 ? 'Aufgaben' : 'Aufgaben für heute')}<b class="wg-a">${done.length}/3</b></div><div class="wg-tasks">${D.t.map((t, i) => `<div class="${done.includes(i) ? 'ok' : ''}"><span>${done.includes(i) ? '✓' : ''}</span><em>${e(t)}</em></div>`).join('')}</div>`; }
    else if (kind === 'picture') b = `<div class="wg-pic"><div class="wg-ptx">${e(D.v[0])}</div><div class="wg-ref wg-a">${e(D.v[1])}</div></div>`;
    else if (kind === 'clock') {
      const side = h < 165 && w >= 320, av = side ? w * .42 : w - 30, long = F({ weekday: 'long', day: 'numeric', month: 'long' }), short = F({ weekday: 'short', day: 'numeric', month: 'short' }); cls = side ? 'side' : '';
      const line = [long + ' · ' + kw, long, short + ' · ' + kw, short].find(x => x.length * 6.7 <= av) || short, ds = Math.max(11.5, Math.min(22, av / (line.length * .57), h * (side ? .13 : .085)));
      b = `<div class="wg-ck"><div class="wg-clock" data-clock>${this.time(now, en)}</div><div class="wg-date" style="font-size:${ds.toFixed(1)}px">${e(line)}</div></div>${side || h >= 150 ? `<div class="wg-text" data-fit><span>${e(D.v[0])}</span></div><div class="wg-ref">${e(D.v[1])}</div>` : ''}`;
    } else if (kind === 'day') {
      const a = this.agenda(p, now, D.z), side = w >= h * 1.4 && w >= 230; cls = side ? 'side' : '';
      b = `<div class="wg-band"><span>${e(F({ weekday: 'long' }))}</span>${side ? `<span>${kw}</span>` : ''}</div><div class="wg-sheet"><div class="wg-num"><b>${num}</b><small>${e(F({ month: 'long' }))}${side ? '' : ' · ' + kw}</small></div>${side ? this.agendaHtml(a, 1) : ''}</div>`;
    } else if (kind === 'calendar') {
      const a = this.agenda(p, now, D.z), weeks = w >= 235;
      if (w >= 390 && w > h * 1.25 && h >= 165) { cls = 'side'; b = `<div class="wg-lf">${title(e(F({ weekday: 'long' })))}<div class="wg-dn">${num}</div><div class="wg-sub">${e(F({ month: 'long' }))} · ${kw}</div>${this.agendaHtml(a, h > 300 ? 3 : 1, h > 300)}</div>${this.grid(p, now, true, w * .55, h * .86)}`; }
      else if (h >= 185) b = `<div class="wg-row wg-top">${title(e(F(w < 220 ? { month: 'long' } : { month: 'long', year: 'numeric' })))}<b>${kw}</b></div>${this.grid(p, now, weeks, w - 36, h * (h > 380 ? .5 : h > 215 ? .6 : .7))}${this.agendaHtml(a, h > 420 ? 4 : 1, h > 380)}`;
      else if (w < 235) b = `<div class="wg-tiny"><div class="wg-num"><b>${num}</b></div><div><b class="wg-a">${e(F({ weekday: 'long' }))}</b><span>${e(F({ month: 'long' }))}</span><span>${kw}</span></div></div>${this.agendaHtml(a, 1)}`;
      else { // flach: heute und diese Woche
        const mo = new Date(now); mo.setDate(num - (now.getDay() + 6) % 7); let c = (en ? 'M T W T F S S' : 'M D M D F S S').split(' ').map(x => `<i>${x}</i>`).join('');
        for (let i = 0; i < 7; i++) { const d = new Date(mo); d.setDate(mo.getDate() + i); c += `<b class="${this.key(d) === this.key(now) ? 't' : ''} ${p.cal[this.key(d)] ? 'e' : ''}"><u>${d.getDate()}</u></b>`; }
        b = `<div class="wg-wk" data-flat><div class="wg-num"><b class="wg-a">${num}</b><small>${kw}</small></div><div class="wg-cal" style="grid-template-rows:1fr 1.3fr">${c}</div></div>${this.agendaHtml(a, 1)}`;
      }
    }
    const pic = kind === 'picture' && p.pic ? `background:linear-gradient(180deg,rgba(0,0,0,.05) 35%,rgba(0,0,0,.78)),url('${p.pic}') center 40%/cover;color:#fff` : `background:linear-gradient(150deg,${st[0]},${st[1]});color:${st[3]}`;
    return `<div class="wg wgk-${kind} ${cls} ${kind === 'picture' && p.pic ? 'wg-img' : ''}" style="${pic};--a:${kind === 'picture' && p.pic ? '#F6D49C' : st[2]};--oa:${['hell', 'weiss', 'himmel'].includes(styleId) ? '#fff' : '#1b150b'}">${b}</div>`;
  },
  time(d, en) { return en ? (d.getHours() % 12 || 12) + ':' + String(d.getMinutes()).padStart(2, '0') : String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0'); },
  /** Zeichnet ins Element und wählt die größte Schrift, die wirklich passt. Nie unter 13 px – vorher fallen Überschrift und Quelle weg. */
  mount(el, kind, p, styleId, now = new Date()) {
    el.innerHTML = this.html(kind, p, styleId, now, el.clientWidth || 300, el.clientHeight || 194);
    const box = el.querySelector('[data-fit]'); if (!box) return;
    const sp = box.firstElementChild, wg = el.firstElementChild, top = Math.max(15, Math.min(kind === 'clock' ? 30 : 38, Math.min(el.clientWidth * .1, el.clientHeight * .2))), fits = () => sp.offsetHeight <= box.clientHeight + 1 && sp.scrollWidth <= box.clientWidth + 1;
    const size = min => { let s = top; box.style.fontSize = s + 'px'; while (!fits() && s > min) { s = Math.max(min, s - .5); box.style.fontSize = s + 'px'; } return fits(); };
    if (size(15)) return; const eye = wg.querySelector('.wg-eye'), ref = wg.querySelector('.wg-ref');
    if (eye) { eye.style.display = 'none'; if (size(14)) return; }
    if (ref) { ref.style.display = 'none'; if (size(13)) return; }
    const n = Math.max(1, Math.floor(box.clientHeight / (13 * 1.34))); sp.style.cssText = `display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:${n};overflow:hidden`;
  }
};
if (typeof window !== 'undefined') window.WDG = WDG;
