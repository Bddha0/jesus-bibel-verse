/* Version 3.5 · Feste auf der Startseite, Lesezeit, Anleitung, Nachtmodus, Videos zu den Tönen, Fortschritt mitnehmen */
'use strict';

// ---------- Feste: ein kleines bewegtes Bild oben auf der Startseite ----------
const FEST = {
  advent: ['Gesegneten Advent', 'Blessed Advent', 'Das Licht kommt näher.', 'The light is drawing near.'],
  xmas: ['Frohe Weihnachten!', 'Merry Christmas!', 'Christ, der Retter, ist da. Danke, dass du dabei bist.', 'Christ the Saviour is born. Thank you for being here.'],
  newyear: ['Frohes neues Jahr!', 'Happy New Year!', 'Gott geht mit dir. Jeden Tag.', 'God walks with you. Every day.'],
  good: ['Karfreitag', 'Good Friday', 'Er hat dich bis zum Ende geliebt.', 'He loved you to the very end.'],
  easter: ['Frohe Ostern!', 'Happy Easter!', 'Er ist auferstanden. Er ist wahrhaftig auferstanden!', 'He is risen. He is risen indeed!'],
  pentecost: ['Frohe Pfingsten!', 'Blessed Pentecost!', 'Der Geist Gottes schenkt dir Mut.', 'The Spirit of God gives you courage.'] };
function festToday(d = new Date()) {
  const y = d.getFullYear(), t = new Date(y, d.getMonth(), d.getDate()), md = (d.getMonth() + 1) * 100 + d.getDate(), n = Math.round((t - easter(y)) / 864e5);
  if (md === 1231 || md <= 102) return 'newyear';
  if (md >= 1224 || md <= 106) return 'xmas';
  if (t >= addDays(adv4(y), -21) && md < 1224) return 'advent';
  return n === -2 ? 'good' : n >= 0 && n <= 7 ? 'easter' : n === 49 || n === 50 ? 'pentecost' : '';
}
function festDraw(cv, k, t) {
  const c = cv.getContext('2d'), W = cv.width, H = cv.height, r = n => { const x = Math.sin(n * 127.1) * 43758.5453; return x - Math.floor(x); };
  const g = c.createLinearGradient(0, 0, 0, H), cols = { advent: ['#1a1f4a', '#5a3a6a'], xmas: ['#0b1538', '#2c4a80'], newyear: ['#070a1e', '#2a1e4a'], good: ['#1a1420', '#5a2e2a'], easter: ['#3a5a9a', '#ffc27a'], pentecost: ['#5a2030', '#ff9a4a'] }[k];
  g.addColorStop(0, cols[0]); g.addColorStop(1, cols[1]); c.globalCompositeOperation = 'source-over'; c.globalAlpha = 1; c.fillStyle = g; c.fillRect(0, 0, W, H);
  const glow = (x, y, R, col, a) => { const q = c.createRadialGradient(x, y, 0, x, y, R); q.addColorStop(0, col); q.addColorStop(1, 'transparent'); c.globalAlpha = a; c.fillStyle = q; c.fillRect(x - R, y - R, 2 * R, 2 * R); c.globalAlpha = 1; };
  const night = k !== 'easter' && k !== 'pentecost';
  if (night) for (let i = 0; i < 60; i++) { c.globalAlpha = .25 + .6 * Math.abs(Math.sin(t * (.4 + r(i)) + i)); c.fillStyle = '#fff'; c.beginPath(); c.arc(r(i) * W, r(i + 99) * H * .75, H * .005 * (1 + r(i + 7)), 0, 7); c.fill(); }
  c.globalAlpha = 1; const ground = (h, col) => { c.fillStyle = col; c.beginPath(); c.moveTo(0, H); for (let x = 0; x <= 24; x++) c.lineTo(W * x / 24, H * (1 - h - .07 * Math.sin(x * .55 + h * 20))); c.lineTo(W, H); c.fill(); };
  if (k === 'xmas' || k === 'advent') {
    const x = W * .78, y = H * .27, p = 1 + .12 * Math.sin(t * 1.6); c.globalCompositeOperation = 'lighter'; glow(x, y, H * .5 * p, '#ffe9a8', .55);
    c.fillStyle = '#fff6d8'; for (const [a, b] of [[H * .34 * p, H * .014], [H * .014, H * .46 * p], [H * .12, H * .012]]) { c.beginPath(); c.ellipse(x, y + (b > a ? H * .1 : 0), a, b, 0, 0, 7); c.fill(); }
    c.globalAlpha = .13; c.fillStyle = '#ffe9a8'; c.beginPath(); c.moveTo(x, y); c.lineTo(x - H * .3, H * .86); c.lineTo(x + H * .3, H * .86); c.fill(); c.globalAlpha = 1; c.globalCompositeOperation = 'source-over';
    ground(.2, '#16264e'); const s = H * .3, bx = x, by = H * .9; c.fillStyle = '#0a0f22'; c.beginPath(); c.moveTo(bx - s, by - s * .75); c.lineTo(bx, by - s * 1.35); c.lineTo(bx + s, by - s * .75); c.lineTo(bx + s * .82, by - s * .75); c.lineTo(bx + s * .82, by); c.lineTo(bx - s * .82, by); c.lineTo(bx - s * .82, by - s * .75); c.fill();
    c.fillStyle = '#ffc56a'; c.fillRect(bx - s * .62, by - s * .7, s * 1.24, s * .7); glow(bx, by - s * .3, s * 1.2, '#ffd98a', .5 + .1 * Math.sin(t * 5)); c.fillStyle = '#3a200e'; for (const [dx, h] of [[-.36, .5], [.36, .44]]) { c.beginPath(); c.arc(bx + dx * s, by - h * s, s * .085, 0, 7); c.fill(); c.beginPath(); c.moveTo(bx + dx * s, by - h * s); c.lineTo(bx + (dx - .15) * s, by); c.lineTo(bx + (dx + .15) * s, by); c.fill(); } c.fillRect(bx - s * .17, by - s * .2, s * .34, s * .1); c.fillRect(bx - s * .12, by - s * .12, s * .04, s * .12); c.fillRect(bx + s * .08, by - s * .12, s * .04, s * .12);
    ground(.08, '#dfe8ff'); c.fillStyle = '#fff'; for (let i = 0; i < 70; i++) { const q = .5 + r(i + 3), f = (r(i) + t * .05 * q) % 1; c.globalAlpha = .85 * q / 1.5; c.beginPath(); c.arc((r(i + 50) * W + Math.sin(t * .8 + i) * H * .05 + W) % W, f * H * 1.05, H * .011 * q, 0, 7); c.fill(); }
  } else if (k === 'newyear') {
    c.globalCompositeOperation = 'lighter'; const C = ['#ffd36a', '#ff7a9a', '#7ac8ff', '#a8ff9a', '#d9a8ff'];
    for (let b = 0; b < 5; b++) { const T = 3.2, q = t / T + b * .37, n = Math.floor(q), f = q - n, s = n * 13 + b * 7, x = W * (.42 + .52 * r(s)), y = H * (.18 + .32 * r(s + 1)), R = H * (.2 + .2 * r(s + 2)); if (f < .28) { c.fillStyle = '#ffe9b0'; c.globalAlpha = .9; c.beginPath(); c.arc(x, H - (H - y) * (f / .28), H * .009, 0, 7); c.fill(); continue; }
      const e = (f - .28) / .72, o = 1 - Math.pow(1 - e, 3); c.fillStyle = C[s % 5 < 0 ? 0 : s % 5]; glow(x, y, R * 1.4, C[s % 5], .3 * (1 - e)); for (let i = 0; i < 44; i++) { const a = i * 2.399, d = R * o * (.55 + .45 * r(i + s)); c.globalAlpha = (1 - e) * .95; c.fillStyle = C[s % 5]; c.beginPath(); c.arc(x + d * Math.cos(a), y + d * Math.sin(a) + H * .12 * e * e, H * .0085 * (1.2 - e * .6), 0, 7); c.fill(); } }
    c.globalAlpha = 1; c.globalCompositeOperation = 'source-over'; ground(.12, '#05060f'); c.fillStyle = '#05060f'; c.fillRect(W * .74, H * .56, H * .13, H * .4); c.beginPath(); c.moveTo(W * .74 - H * .02, H * .57); c.lineTo(W * .74 + H * .065, H * .34); c.lineTo(W * .74 + H * .15, H * .57); c.fill(); c.fillRect(W * .74 + H * .058, H * .22, H * .014, H * .14); c.fillRect(W * .74 + H * .035, H * .26, H * .06, H * .014); c.fillStyle = '#ffc56a'; c.fillRect(W * .74 + H * .045, H * .66, H * .04, H * .08);
  } else {
    const x = W * .77, y = H * (k === 'good' ? .7 : .6); c.globalCompositeOperation = 'lighter'; if (k !== 'good') for (let i = 0; i < 14; i++) { const a = i / 14 * 6.283 + t * .06; c.globalAlpha = .1 + .05 * Math.sin(t + i); c.fillStyle = '#fff0b8'; c.beginPath(); c.moveTo(x, y); c.lineTo(x + W * Math.cos(a), y + W * Math.sin(a)); c.lineTo(x + W * Math.cos(a + .2), y + W * Math.sin(a + .2)); c.fill(); }
    glow(x, y, H * .75, k === 'good' ? '#c8563a' : '#fff2c0', .75 + .08 * Math.sin(t * 1.5)); c.globalCompositeOperation = 'source-over'; ground(.26, k === 'easter' ? '#4a7a4a' : '#2a1a1e'); c.fillStyle = k === 'easter' ? '#2e4a34' : '#160c10';
    if (k === 'pentecost') { c.globalCompositeOperation = 'lighter'; for (let i = 0; i < 7; i++) { const X = W * (.42 + i * .085), h = H * (.2 + .05 * Math.sin(t * 6 + i * 2)); glow(X, H * .72, h, '#ffb04a', .8); c.fillStyle = '#ffdf8a'; c.beginPath(); c.moveTo(X, H * .72 - h); c.quadraticCurveTo(X + H * .07, H * .7, X, H * .78); c.quadraticCurveTo(X - H * .07, H * .7, X, H * .72 - h); c.fill(); } c.globalCompositeOperation = 'source-over'; }
    else for (const [dx, h] of [[-.42, .3], [0, .44], [.42, .3]]) { const X = x + dx * H, q = H * .024; c.fillRect(X - q, H * .76 - h * H, q * 2, h * H + H * .1); c.fillRect(X - h * H * .27, H * .76 - h * H * .76, h * H * .54, q * 2); }
    if (k === 'easter') { ground(.12, '#3a663c'); for (let i = 0; i < 26; i++) { const X = r(i) * W, Y = H * (.88 + .1 * r(i + 5)) + Math.sin(t * 1.3 + i) * 1.5; c.fillStyle = ['#fff', '#ffe08a', '#ffb3c8'][i % 3]; for (let p = 0; p < 5; p++) { c.beginPath(); c.arc(X + H * .013 * Math.cos(p * 1.257), Y + H * .013 * Math.sin(p * 1.257), H * .01, 0, 7); c.fill(); } }
      for (let i = 0; i < 4; i++) { const v = (r(i) + t * .035) % 1, X = W * (1.1 - 1.2 * v), Y = H * (.2 + .13 * i) + Math.sin(t + i) * H * .04, w = Math.sin(t * 7 + i) * H * .045; c.strokeStyle = '#fff'; c.lineWidth = H * .013; c.lineCap = 'round'; c.beginPath(); c.moveTo(X - H * .06, Y - w); c.quadraticCurveTo(X - H * .02, Y - w * .2 - H * .01, X, Y); c.quadraticCurveTo(X + H * .02, Y - w * .2 - H * .01, X + H * .06, Y - w); c.stroke(); } }
  }
  c.globalAlpha = 1;
}
const _heute35 = PAGES.heute;
PAGES.heute = async () => {
  await _heute35(); const k = window.TEST_FEST || festToday(); if (!k || $('#festCard')) return; const f = FEST[k], h1 = $('#main h1'); if (!h1) return;
  const d = document.createElement('div'); d.id = 'festCard'; d.className = 'fest'; d.innerHTML = `<canvas></canvas><div><b>${L(f[0], f[1])}</b><span>${L(f[2], f[3])}</span></div>`; h1.after(d);
  const cv = d.querySelector('canvas'), q = Math.min(2, devicePixelRatio || 1), calm = matchMedia('(prefers-reduced-motion: reduce)').matches; let last = 0;
  const step = now => { if (!cv.isConnected) return; if (!document.hidden && now - last > 38) { last = now; const w = Math.round(cv.clientWidth * q), h = Math.round(cv.clientHeight * q); if (w && (cv.width !== w || cv.height !== h)) { cv.width = w; cv.height = h; } if (w) festDraw(cv, k, now / 1000 + 20); } if (!calm) requestAnimationFrame(step); }; requestAnimationFrame(step);
};

// ---------- Lesezeit: wer wirklich liest und umblättert, bekommt still Senfkörner ----------
const Reading = { turned: false, last: Date.now(), run: 0, key: '',
  day() { const t = Game.today(), r = Game.d.rt; return r && r.d === t ? r : (Game.d.rt = { d: t, m: 0 }); },
  page(k) { if (k !== this.key) { this.turned = this.key !== ''; this.key = k; } this.last = Date.now(); },
  minute() {
    if (tab !== 'bibel' || document.hidden || !this.key) { if (Date.now() - this.last > 30 * 6e4) this.run = 0; return; }
    if (Date.now() - this.last > 12 * 6e4) return;           // liegt nur offen da
    const r = this.day(); if (this.run >= 300 || r.m >= 480) return; // 5 Stunden am Stück, 8 Stunden am Tag
    this.run++; r.m++; this.part = (this.part || 0) + 1; if (this.part >= 5 && this.turned) { this.part = 0; this.turned = false; Game.award(3, null, null, true); } else Game.save();
  } };
setInterval(() => Reading.minute(), 6e4);
['pointerdown', 'wheel', 'touchmove', 'keydown'].forEach(e => addEventListener(e, () => { if (tab === 'bibel') Reading.last = Date.now(); }, { passive: true, capture: true }));
const _bibel35 = PAGES.bibel;
PAGES.bibel = async (o = {}) => { await _bibel35(o); const k = S.pos.b + '.' + S.pos.c; Reading.page(k); clearTimeout(Reading.t); Reading.t = setTimeout(() => { if (tab === 'bibel' && Reading.key === k) Game.award(10, 'read.' + Game.today() + '.' + k, 'read', true); }, 15000); };

// ---------- So funktioniert alles ----------
const GUIDE = () => [
  ['🌱', L('Senfkörner & Ränge', 'Mustard seeds & ranks'), L('Mit Senfkörnern steigst du durch 40 Ränge auf, vom Suchenden bis zum Propheten. Am Tag sind bis zu 2.500 möglich. Den letzten Rang gibt es nach einem Abschlusstest.', 'Mustard seeds take you through 40 ranks, from Seeker to Prophet. Up to 2,500 count per day. The last rank comes after a final test.')],
  ['✅', L('Aufgaben', 'Tasks'), L('Drei am Tag, je 60 Senfkörner, dazu 20 für alle drei. Erledigte Aufgaben kannst du bis zum nächsten Tag so oft ansehen, wie du willst. Punkte gibt es dafür nur einmal.', 'Three a day, 60 seeds each, plus 20 for all three. You can look at finished tasks as often as you like until the next day. Seeds are given only once.')],
  ['📖', L('In der Bibel lesen', 'Reading the Bible'), L('Jedes Kapitel bringt einmal am Tag 10 Senfkörner. Wer länger liest und dabei weiterblättert, bekommt alle 5 Minuten still 3 dazu. Das zählt bis zu 5 Stunden am Stück und höchstens 8 Stunden am Tag.', 'Every chapter gives 10 seeds once a day. If you keep reading and turning pages, you quietly get 3 more every 5 minutes. This counts for up to 5 hours in a row and 8 hours a day.')],
  ['🙏', L('Gebete', 'Prayers'), L('5 Senfkörner je Gebet, bis zu 10 Gebete am Tag. Weiterbeten kannst du immer.', '5 seeds per prayer, up to 10 prayers a day. You can always keep praying.')],
  ['❓', L('Quiz & Spiele', 'Quizzes & games'), L('Beim Quiz des Tages gibt es 5 je richtiger Antwort und 3 Abzug je falscher. Gewonnene Spiele bringen 1 bis 2, höchstens 10 am Tag. Dein Rang geht nie verloren.', 'The daily quiz gives 5 per right answer and takes 3 per wrong one. Games give 1 to 2 per win, up to 10 a day. You never lose your rank.')],
  ['🐑', L('Arche-Freunde', 'Ark Friends'), L('Such dir einen von 50 Freunden aus: Tiere, Fantasiefiguren und Bibelhelden. Sie wohnen in fünf Zimmern, unten in der Leiste oder per Wischen wechselst du. In der Küche ziehst du das Futter zum Mund, im Bad erst Seife, dann Dusche, im Schlafzimmer machst du das Licht aus. Der Hut-Knopf öffnet den Kleiderschrank mit Hüten, Frisuren, Brillen, Schmuck, Uhren, Tattoos, Kleidung, Deko und Tapeten. Anprobieren ist gratis, gekauft wird mit Groschen, die du beim Pflegen und Spielen verdienst, nie mit echtem Geld. Pflege lässt deinen Freund wachsen: groß ist es frühestens nach gut drei Wochen, und eure Freundschaft wächst danach weiter bis Stufe 50. Es stirbt nie: Vergisst du es einmal, wird es nur traurig und hungrig. Im Wolkenflug, im Hüpflauf und beim Manna-Fangen jagt ihr eurem Rekord nach. Auf Spaziergängen findet ihr Bibelverse und geht den Jesus-Weg: 24 Stationen aus dem Leben Jesu mit je einer Frage. Im Garten säst du Korn, Karotten und Senf als Futter. Senfkörner gibt es für Spaziergänge, richtige Antworten, geernteten Senf und wenn dein Tier wächst.', 'Choose one of 50 friends: animals, fantasy figures and Bible heroes. They live in five rooms; switch with the bar below or by swiping. In the kitchen you drag food to the mouth, in the bathroom use soap first, then the shower, and in the bedroom you turn off the light. The hat button opens the wardrobe with hats, hairstyles, glasses, jewellery, watches, tattoos, clothes, decor and wallpaper. Trying on is free; you buy with coins earned by caring and playing, never with real money. Care makes your friend grow: it is fully grown after three weeks at the earliest, and your friendship keeps growing up to level 50. It never dies: if you forget it for a while, it only gets sad and hungry. Chase your best score in Cloud flight, Jump & run and Catch the manna. On walks you find Bible verses and follow the way of Jesus: 24 stations from his life with one question each. In the garden you sow grain, carrots and mustard as food. You earn mustard seeds for walks, correct answers, harvested mustard and when your pet grows.')],
  ['🔥', L('Flamme', 'Flame'), L('Sie zählt die Tage hintereinander, an denen du etwas gemacht hast. Ein Tag Pause setzt sie zurück.', 'It counts the days in a row on which you did something. One missed day resets it.')],
  ['🎧', L('Töne', 'Sounds'), L('Tippe auf das große Bild für den ganzen Bildschirm. Der Mond-Knopf öffnet den Nachtmodus mit dunkler Uhr. Der Ton läuft auch bei ausgeschaltetem Bildschirm weiter.', 'Tap the big picture for full screen. The moon button opens night mode with a dim clock. The sound keeps playing with the screen off.')],
  ['🔒', L('Deine Daten', 'Your data'), L('Fortschritt, Gebete und Notizen bleiben auf deinem Gerät. Nur Fragen an die Bibel-KI und das Wetter brauchen das Internet.', 'Progress, prayers and notes stay on your device. Only questions to the Bible AI and the weather need the internet.')]];
const SAVE_KEYS = k => !/key|token|cache|weather|chat/i.test(k);
PAGES.anleitung = async () => {
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost back-btn" id="back">‹ ${L('Mehr', 'More')}</button><h1>${L('So funktioniert alles', 'How everything works')}</h1><p class="sub">${L('Kurz erklärt: was die App kann und wofür es Senfkörner gibt.', 'In short: what the app can do and what gives you seeds.')}</p>
    ${GUIDE().map(g => `<div class="card guide"><span>${g[0]}</span><div><b>${g[1]}</b><p>${g[2]}</p></div></div>`).join('')}
    <h2>${L('Fortschritt mitnehmen', 'Take your progress with you')}</h2><div class="card"><p style="margin:0 0 12px;line-height:1.5">${window.Capacitor ? L('Vor einer neuen Version muss die alte App auf Android gelöscht werden. Kopiere vorher deinen Fortschritt, bewahre ihn in einer Notiz auf und füge ihn danach hier wieder ein.', 'On Android the old app has to be uninstalled before a new version. Copy your progress first, keep it in a note and paste it back here afterwards.') : L('Kopiere deinen Fortschritt und füge ihn auf einem anderen Gerät hier wieder ein.', 'Copy your progress and paste it here on another device.')}</p>
      <div class="row" style="gap:8px;flex-wrap:wrap"><button class="btn small" id="svOut">📋 ${L('Fortschritt kopieren', 'Copy progress')}</button><button class="btn small ghost" id="svIn">📥 ${L('Einfügen', 'Paste')}</button></div></div></div>`;
  $('#back').onclick = () => go('mehr');
  $('#svOut').onclick = async () => { const o = {}; for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i), v = localStorage.getItem(k); if (SAVE_KEYS(k) && v.length < 2e5) o[k] = v; } const s = 'JBV1:' + btoa(unescape(encodeURIComponent(JSON.stringify(o)))); try { await navigator.clipboard.writeText(s); toast(L('Kopiert. Bewahre den Text in einer Notiz auf.', 'Copied. Keep the text in a note.')); } catch { sheet(`<h1 style="margin-top:0">${L('Fortschritt kopieren', 'Copy progress')}</h1><textarea class="field" rows="8" readonly id="svT"></textarea>`); $('#svT').value = s; $('#svT').select(); } };
  $('#svIn').onclick = () => { sheet(`<h1 style="margin-top:0">${L('Fortschritt einfügen', 'Paste progress')}</h1><p class="sub">${L('Das ersetzt den Stand auf diesem Gerät.', 'This replaces the progress on this device.')}</p><textarea class="field" rows="6" id="svT"></textarea><button class="btn full" id="svGo" style="margin-top:12px">${L('Übernehmen', 'Apply')}</button>`);
    $('#svGo').onclick = () => { try { const t = $('#svT').value.trim(); if (!t.startsWith('JBV1:')) throw 0; const o = JSON.parse(decodeURIComponent(escape(atob(t.slice(5))))); for (const k in o) if (SAVE_KEYS(k) && typeof o[k] === 'string') { JSON.parse(o[k]); localStorage.setItem(k, o[k]); } location.reload(); } catch { toast(L('Das ist kein gültiger Fortschritt.', 'This is not a valid progress text.')); } }; };
};
// ---------- Inhalte: alles auf einer Seite ----------
const CONTENTS = () => [
  [L('Quiz', 'Quizzes'), [['❓', L('Quiz des Tages', 'Daily quiz'), L('Jeden Tag 5 neue Fragen', '5 new questions every day'), () => go('quiz')], ['📜', L('Propheten-Quiz', 'Prophet quiz'), L('Über 460 Fragen', 'More than 460 questions'), () => cTile(/Propheten-Quiz|Prophet quiz/)], ['🔥', L('Bibel-Quiz', 'Bible quiz'), L('Drei Schwierigkeiten', 'Three levels'), () => cTile(/^\W*(Bibel-Quiz|Bible quiz)/)]]],
  [L('Spiele', 'Games'), [['🐑', L('Arche-Freunde', 'Ark Friends'), L('Tier pflegen und Jesus kennenlernen', 'Care for your pet and get to know Jesus'), () => go('tier')], ['🎮', L('Alle Spiele', 'All games'), L('Puzzle, Memory, Lückentext und mehr', 'Puzzle, memory, fill the gap and more'), () => go('spiele')], ['🔎', L('Bibel-Wortsuche', 'Bible word search'), L('Finde 6 biblische Wörter', 'Find 6 Bible words'), () => go('spiele', { g: 'wortsuche' })], ['🕯️', L('Licht der Welt', 'Light of the world'), L('Zünde Kerzen an', 'Light candles'), () => go('spiele', { g: 'candle' })]]],
  [L('Hören', 'Listen'), [['🎧', L('Töne', 'Sounds'), L('Regen, Feuer, Meer, Aquarium, Nachtmodus', 'Rain, fire, sea, aquarium, night mode'), () => go('toene')]]],
  [L('Bibel & Gebet', 'Bible & prayer'), [['📖', L('Bibel', 'Bible'), L('9 Übersetzungen, Suche, Vorlesen', '9 translations, search, read aloud'), () => go('bibel')], ['🙏', L('Gebete', 'Prayers'), L('Für morgens, abends und jede Lage', 'For morning, evening and every situation'), () => go('beten')], ['⛪', L('Kalender', 'Calendar'), L('Feste, Gedenktage, Geschichte', 'Feasts, memorials, history'), () => go('kalender')], ['❝', L('Sprüche', 'Quotes'), L('Über 500 mit Quelle', 'More than 500 with source'), () => go('sprueche')]]],
  [L('Bilder', 'Pictures'), [['🖼', 'Wallpaper', L('Gemälde und Farben mit Vers', 'Paintings and colors with a verse'), () => go('wallpaper')]]],
  [L('Dein Weg', 'Your path'), [['⛰', L('Alle 40 Ränge', 'All 40 ranks'), L('Vom Suchenden bis zum Propheten', 'From Seeker to Prophet'), async () => { await content(); showRanks(); }], ['🏅', L('Belohnungen', 'Rewards'), L('Abzeichen und Kerzenfarben', 'Badges and candle colors'), () => go('belohnungen')]]]];
async function cTile(re) { await go('wachsen'); for (let i = 0; i < 20; i++) { const b = [...document.querySelectorAll('#main button')].find(x => re.test((x.querySelector('b') || x).textContent.trim())); if (b) return b.click(); await new Promise(r => setTimeout(r, 100)); } }
PAGES.inhalte = async () => {
  const C = CONTENTS(); $('#main').innerHTML = `<div class="page"><button class="btn small ghost back-btn" id="back">‹ ${L('Mehr', 'More')}</button><h1>${L('Inhalte', 'Contents')}</h1>${C.map((g, i) => `<h2>${g[0]}</h2><div class="card">${g[1].map((x, j) => `<button class="list-item" data-in="${i}.${j}"><span style="font-size:1.3em;width:32px">${x[0]}</span><div class="grow"><b>${x[1]}</b><small>${x[2]}</small></div><span class="chev">›</span></button>`).join('')}</div>`).join('')}</div>`;
  $('#back').onclick = () => go('mehr'); document.querySelectorAll('[data-in]').forEach(b => b.onclick = () => { const [i, j] = b.dataset.in.split('.'); C[i][1][j][3](); });
};
const _mehr35 = PAGES.mehr;
PAGES.mehr = async o => { await _mehr35(o); if (inDarst || inVoice || $('#guideLink')) return; const h1 = $('#main h1'); if (!h1) return; const d = document.createElement('div'); d.className = 'card'; d.id = 'guideLink'; d.style.cursor = 'pointer'; d.innerHTML = `<div class="row"><span style="font-size:1.2em">💡</span><div style="flex:1"><b>${L('So funktioniert alles', 'How everything works')}</b><br><small class="muted">${L('Senfkörner, Ränge, Lesezeit, Fortschritt mitnehmen', 'Seeds, ranks, reading time, take your progress along')}</small></div><span class="chev">›</span></div>`; d.onclick = () => go('anleitung'); $('#main .page').append(d); const f = $('#main .page .fine'); if (f) f.before(d); const c = document.createElement('div'); c.className = 'card'; c.id = 'contentsLink'; c.style.cursor = 'pointer'; c.innerHTML = `<div class="row"><span style="font-size:1.2em">🗂</span><div style="flex:1"><b>${L('Inhalte', 'Contents')}</b><br><small class="muted">${L('Quizze, Spiele, Töne, Sprüche, Wallpaper – alles auf einen Blick', 'Quizzes, games, sounds, quotes, wallpapers – all in one place')}</small></div><span class="chev">›</span></div>`; c.onclick = () => go('inhalte'); const h2 = $('#main .page h2'); if (h2) h2.before(c); };

// ---------- Videos zu den Tönen (20 Sekunden, nahtlose Schleife). Fehlt eines, bleibt das gezeichnete Bild. ----------
const Vid = { bad: {},
  // Hochkant gibt es eine eigene Fassung; fehlt sie, ist das ganze Bild zu sehen, mit weich verlängertem Hintergrund
  pick(s, tall) { const ok = n => n && !(Vid.bad[n] > 2); return !s ? '' : tall && ok(s.h) ? s.h : ok(s.v) ? s.v : ''; },
  put(box, s) {
    if (!box) return; let v = box.querySelector('video.tn-vid'), g = box.querySelector('.tn-back'); const tall = box.clientHeight > box.clientWidth * 1.2, n = Vid.pick(s, tall), calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (!n) { if (v) v.remove(); if (g) g.remove(); return; } const u = 'data/videos/' + n, va = n === s.h && n !== s.v ? 9 / 16 : 16 / 9, ba = box.clientWidth / Math.max(1, box.clientHeight), fit = box.id === 'tnFull' && Math.abs(ba / va - 1) > .04;
    if (!v) { v = document.createElement('video'); v.className = 'tn-vid'; v.muted = true; v.loop = true; v.playsInline = true; v.disablePictureInPicture = true; v.preload = 'auto'; v.onerror = () => { const n = v.dataset.v; console.warn('Video', n, v.error && v.error.code); v.remove(); if (n) { Vid.bad[n] = (Vid.bad[n] || 0) + 1; if (Vid.bad[n] < 3 || Vid.bad[n] === 3) setTimeout(toneUI, 900 * Vid.bad[n]); } }; box.querySelector('.tn-cv').after(v); }
    if (fit) { if (!g) { g = document.createElement('div'); g.className = 'tn-back'; box.querySelector('.tn-cv').after(g); } g.style.backgroundImage = `url(${u}.jpg)`; } else if (g) g.remove(); v.classList.toggle('fit', fit); v.classList.toggle('wide', fit && ba > va); v.classList.toggle('low', fit && ba < va && va > 1); v.style.aspectRatio = fit ? String(va) : '';
    if (v.dataset.v !== n) { v.dataset.v = n; v.poster = u + '.jpg'; v.src = u + '.mp4'; }
    if (TN.on && !calm && !document.hidden) { if (v.paused) v.play().catch(() => {}); } else if (!v.paused) v.pause();
  },
  pic(cv, s) { const u = s && s.v ? 'data/videos/' + s.v : ''; if (!u) return; const i = new Image(); i.onload = () => { if (!cv.isConnected) return; const c = cv.getContext('2d'), k = Math.max(cv.width / i.width, cv.height / i.height); c.drawImage(i, (cv.width - i.width * k) / 2, (cv.height - i.height * k) / 2, i.width * k, i.height * k); }; i.src = u + '.jpg'; } };
const _toneUI35 = toneUI;
toneUI = function () { _toneUI35(); if (!TN.list) return; const s = tById(TN.id) || TN.list.sounds[0]; Vid.put($('.tn-hero'), s); Vid.put($('#tnFull'), s); };
const _sceneDraw = Scene.draw;
Scene.draw = (cv, s, t) => { _sceneDraw.call(Scene, cv, s, t); if (cv && s && (cv.closest('.tn-pic') || cv.closest('#tnMini'))) Vid.pic(cv, s); };
let vidT; addEventListener('resize', () => { clearTimeout(vidT); vidT = setTimeout(() => { if (TN.list && $('#tnFull')) toneUI(); }, 200); });
document.addEventListener('visibilitychange', () => { if ($('.tn-hero') || $('#tnFull')) toneUI(); });

// ---------- Nachtmodus: dunkle Uhr fürs Handy neben dem Bett ----------
let nightLock = null;
async function openNight() {
  if ($('#night')) return; const d = document.createElement('div'); d.id = 'night'; d.innerHTML = `<div class="n-in"><b></b><span></span><p></p><div class="n-ctl"><button class="tn-play" aria-label="Pause"></button><button class="chip n-t"></button><button class="chip n-x">${L('Beenden', 'Close')}</button></div></div>`; document.body.appendChild(d);
  const wake = async () => { try { nightLock = await navigator.wakeLock.request('screen'); } catch {} }; wake();
  try { await document.documentElement.requestFullscreen({ navigationUI: 'hide' }); await screen.orientation.lock('landscape'); } catch {}
  let off, n = 0; const tick = () => { if (!d.isConnected) return; const x = new Date(); d.querySelector('b').textContent = x.toLocaleTimeString(LOCALE(), { hour: '2-digit', minute: '2-digit' }).replace(/\s?[AP]M/i, ''); d.querySelector('span').textContent = x.toLocaleDateString(LOCALE(), { weekday: 'long', day: 'numeric', month: 'long' }); const s = tById(TN.id); d.querySelector('p').textContent = (TN.on && s ? '♪ ' + tName(s) + (TN.until ? ' · 🌙 ' + leftText() : '') : '') + (WKR.on ? '   ⏰ ' + wkTime() : ''); d.querySelector('.tn-play').innerHTML = TN.on ? T_IC.pause : T_IC.play; d.querySelector('.n-t').textContent = '🌙 ' + (TN.until ? leftText() : L('Timer', 'Timer')); const m = Math.floor(Date.now() / 6e4); d.querySelector('.n-in').style.transform = `translate(${Math.sin(m * .9) * 14}px, ${Math.cos(m * .7) * 10}px)`; setTimeout(tick, 1000); };
  const bright = () => { d.classList.add('on'); clearTimeout(off); off = setTimeout(() => d.classList.remove('on'), 6000); };
  d.addEventListener('click', e => { const was = d.classList.contains('on'); bright(); if (!was) return; if (e.target.closest('.tn-play')) { Tones.toggle(); } else if (e.target.closest('.n-t')) timerSheet(); else if (e.target.closest('.n-x')) closeNight(); });
  tick(); bright(); Vid.put($('#tnFull'), null); const v = $('#tnFull video'); if (v) v.pause();
}
function closeNight() { const d = $('#night'); if (d) d.remove(); try { if (nightLock) nightLock.release(); nightLock = null; } catch {} try { screen.orientation.unlock(); } catch {} if (document.fullscreenElement) document.exitFullscreen().catch(() => {}); if (TN.list) toneUI(); }
document.addEventListener('keydown', e => { if (e.key === 'Escape' && $('#night')) closeNight(); });
// Nur das Video: einmal tippen blendet alles aus, noch einmal tippen holt es zurück, nach 10 Sekunden von selbst
let cleanT; function cleanLater() { clearTimeout(cleanT); cleanT = setTimeout(() => { const d = $('#tnFull'); if (!d) return; if (!TN.on || $('#night') || ($('#sheet') && !$('#sheet').hidden) || d.contains(document.activeElement) && document.activeElement.matches(':focus-visible') && document.activeElement.matches('button')) return cleanLater(); d.classList.add('clean'); }, window.TEST_CLEAN || 10000); }
function cleanInit(d) { let x0 = 0, y0 = 0; d.addEventListener('pointerdown', e => { x0 = e.clientX; y0 = e.clientY; cleanLater(); }); d.addEventListener('input', cleanLater);
  d.addEventListener('click', e => { if (Math.hypot(e.clientX - x0, e.clientY - y0) > 12) return; if (d.classList.contains('clean')) d.classList.remove('clean'); else if (!e.target.closest('button, input, label')) d.classList.add('clean'); cleanLater(); }); cleanLater(); }
document.addEventListener('keydown', () => { const d = $('#tnFull'); if (d) { d.classList.remove('clean'); cleanLater(); } });
const _openTP = openTonePlayer;
openTonePlayer = function () { _openTP(); const D = $('#tnFull'); if (D && !D.dataset.c) { D.dataset.c = 1; cleanInit(D); } const t = $('#tnFull .f-top'); if (!t || t.querySelector('.f-n8')) return; const b = document.createElement('button'); b.className = 'f-n8'; b.setAttribute('aria-label', L('Nachtmodus', 'Night mode')); b.title = L('Nachtmodus', 'Night mode'); b.textContent = '🌙'; b.onclick = openNight; t.insertBefore(b, t.lastElementChild); };
