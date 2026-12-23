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
    verse: ['Vers des Tages', 'Verse of the day', '✝', 'heute'], calendar: ['Kalender', 'Calendar', '📅', 'kalender'], tasks: ['Aufgaben', 'Tasks', '✅', 'wachsen'], rank: ['Mein Rang', 'My rank', '⛰', 'wachsen'],
    saying: ['Spruch des Tages', 'Quote of the day', '❝', 'sprueche'], fav: ['Lieblingsspruch', 'Favorite quote', '♥', 'sprueche'], bible: ['Weiterlesen', 'Keep reading', '📖', 'bibel'], picture: ['Bild', 'Picture', '🖼', 'wallpaper']
  },
  esc: s => String(s == null ? '' : s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])),
  key: d => d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'),
  day(p, d = new Date()) {
    const k = this.key(d), hit = p.days.find(x => x.d === k); if (hit) return hit;
    return p.days[Math.floor(d.getTime() / 864e5) % p.days.length];
  },
  fit(t) { const n = t.length; return n < 45 ? 1.35 : n < 80 ? 1.15 : n < 130 ? 1 : n < 190 ? .86 : n < 260 ? .75 : .66; },
  html(kind, p, styleId, now = new Date()) {
    const e = this.esc, en = p.lang === 'en', st = this.styles[styleId] || this.styles.nacht, D = this.day(p, now), K = this.kinds[kind] || this.kinds.verse;
    const eye = t => `<div class="wg-eye">${e(t)}</div>`;
    const text = (t, r, title) => `${eye(title || K[en ? 1 : 0])}<div class="wg-text" style="--k:${this.fit(t)}">${e(t)}</div><div class="wg-ref">${e(r)}</div>`;
    let b = '';
    if (kind === 'verse') b = text(D.v[0], D.v[1]);
    else if (kind === 'saying') b = text(D.s[0], D.s[1]);
    else if (kind === 'fav') b = p.fav ? text(p.fav[0], p.fav[1]) : text(en ? 'Tap the heart on a quote – it will appear here.' : 'Tippe bei einem Spruch auf das Herz – dann steht er hier.', '');
    else if (kind === 'bible') b = `${eye(K[en ? 1 : 0])}<div class="wg-big">${e(p.bible[0])}</div><div class="wg-text wg-clip" style="--k:.86">${e(p.bible[1])}</div>`;
    else if (kind === 'rank') b = `${eye((en ? 'Rank ' : 'Rang ') + p.rank.l + (en ? ' of ' : ' von ') + p.rank.of)}<div class="wg-big">${e(p.rank.n)}</div><div class="wg-ref">${e(p.rank.d)}</div>
      <div style="flex:1"></div><div class="wg-bar"><i style="width:${p.rank.p}%"></i></div><div class="wg-row"><span>🌱 ${p.rank.xp}</span><span>🔥 ${p.rank.s}</span></div>`;
    else if (kind === 'tasks') { const done = (p.done && p.done[this.key(now)]) || []; b = `${eye(en ? 'Today’s tasks' : 'Aufgaben für heute')}<div class="wg-tasks">${D.t.map((t, i) => `<div class="${done.includes(i) ? 'ok' : ''}"><span>${done.includes(i) ? '✓' : ''}</span>${e(t)}</div>`).join('')}</div><div class="wg-ref">${done.length}/3 ${en ? 'done' : 'erledigt'}</div>`; }
    else if (kind === 'picture') b = `<div class="wg-pic"><div class="wg-text" style="--k:${this.fit(D.v[0]) * .92}">${e(D.v[0])}</div><div class="wg-ref">${e(D.v[1])}</div></div>`;
    else if (kind === 'calendar') {
      const y = now.getFullYear(), m = now.getMonth(), pad = (new Date(y, m, 1).getDay() + 6) % 7, n = new Date(y, m + 1, 0).getDate(), ev = p.cal[this.key(now)];
      let c = (en ? 'M T W T F S S' : 'M D M D F S S').split(' ').map(x => `<i>${x}</i>`).join('') + '<b></b>'.repeat(pad);
      for (let d = 1; d <= n; d++) c += `<b class="${d === now.getDate() ? 't' : ''} ${p.cal[this.key(new Date(y, m, d))] ? 'e' : ''}">${d}</b>`;
      b = `${eye(now.toLocaleDateString(en ? 'en-US' : 'de-DE', { month: 'long', year: 'numeric' }))}<div class="wg-cal">${c}</div><div class="wg-ref" style="margin-top:auto">${e(ev || D.z)}</div>`;
    }
    const pic = kind === 'picture' && p.pic ? `background:linear-gradient(180deg,rgba(0,0,0,.05) 30%,rgba(0,0,0,.72)),url('${p.pic}') center/cover;color:#fff` : `background:linear-gradient(150deg,${st[0]},${st[1]});color:${kind === 'picture' && !p.pic ? st[3] : st[3]}`;
    return `<div class="wg wgk-${kind}" style="${pic};--a:${kind === 'picture' && p.pic ? '#F6D49C' : st[2]};--oa:${['hell', 'weiss', 'himmel'].includes(styleId) ? '#fff' : '#1b150b'}">${b}</div>`;
  }
};
if (typeof window !== 'undefined') window.WDG = WDG;
