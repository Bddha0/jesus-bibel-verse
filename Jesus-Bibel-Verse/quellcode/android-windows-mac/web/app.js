/* Jesus – Bibel & Verse · Android & Windows · Version 1.0 */
'use strict';

// ---------- Speicher ----------
const store = {
  get(k, d) { try { const v = localStorage.getItem('jbv.' + k); return v === null ? d : JSON.parse(v); } catch { return d; } },
  set(k, v) { try { localStorage.setItem('jbv.' + k, JSON.stringify(v)); } catch {} }
};
// Erster Start: Sprache der App = Systemsprache (Deutsch, sonst Englisch) – später unter Darstellung änderbar
if (store.get('lang', null) === null) store.set('lang', /^de\b/i.test((navigator.languages && navigator.languages[0]) || navigator.language || 'en') ? 'de' : 'en');
window.APP_LANG = store.get('lang', 'de');
const EN_MODE = window.APP_LANG === 'en';
const LOCALE = () => EN_MODE ? 'en-US' : 'de-DE';
const S = {
  trOn: store.get('trOn', ''),
  theme: store.get('theme', 'dark'), accent: store.get('accent', 'gold'), fs: store.get('fs', 1), bibleFs: store.get('bibleFs', 1),
  glass: store.get('glass', true), tr: (EN_MODE && !store.get('trManual', false) && store.get('tr', 'en') !== 'en') ? 'en' : store.get('tr', EN_MODE ? 'en' : 'de'), pos: store.get('pos', { b: 43, c: 3 }),
  font: store.get('font', 'system'), bibleFont: store.get('bibleFont', 'serif'),
};
const DESK = window.desktop || null;
const $ = (s, el = document) => el.querySelector(s);
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// ---------- Daten ----------
const BOOKS = ["1. Mose", "2. Mose", "3. Mose", "4. Mose", "5. Mose", "Josua", "Richter", "Rut", "1. Samuel", "2. Samuel", "1. Könige", "2. Könige", "1. Chronik", "2. Chronik", "Esra", "Nehemia", "Ester", "Hiob", "Psalm", "Sprüche", "Prediger", "Hoheslied", "Jesaja", "Jeremia", "Klagelieder", "Hesekiel", "Daniel", "Hosea", "Joel", "Amos", "Obadja", "Jona", "Micha", "Nahum", "Habakuk", "Zefanja", "Haggai", "Sacharja", "Maleachi", "Matthäus", "Markus", "Lukas", "Johannes", "Apostelgeschichte", "Römer", "1. Korinther", "2. Korinther", "Galater", "Epheser", "Philipper", "Kolosser", "1. Thessalonicher", "2. Thessalonicher", "1. Timotheus", "2. Timotheus", "Titus", "Philemon", "Hebräer", "Jakobus", "1. Petrus", "2. Petrus", "1. Johannes", "2. Johannes", "3. Johannes", "Judas", "Offenbarung"];
const BOOKS_EN = ["Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy", "Joshua", "Judges", "Ruth", "1 Samuel", "2 Samuel", "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles", "Ezra", "Nehemiah", "Esther", "Job", "Psalm", "Proverbs", "Ecclesiastes", "Song of Solomon", "Isaiah", "Jeremiah", "Lamentations", "Ezekiel", "Daniel", "Hosea", "Joel", "Amos", "Obadiah", "Jonah", "Micah", "Nahum", "Habakkuk", "Zephaniah", "Haggai", "Zechariah", "Malachi", "Matthew", "Mark", "Luke", "John", "Acts", "Romans", "1 Corinthians", "2 Corinthians", "Galatians", "Ephesians", "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians", "1 Timothy", "2 Timothy", "Titus", "Philemon", "Hebrews", "James", "1 Peter", "2 Peter", "1 John", "2 John", "3 John", "Jude", "Revelation"];

// Deutsche Bibelstelle → englische Schreibweise („Römer 8,31“ → „Romans 8:31“)
const BOOK_IDX = BOOKS.map((b, i) => [b, i]).sort((a, b) => b[0].length - a[0].length);
function refEn(s) {
  if (!s) return s; let o = String(s);
  for (const [b, i] of BOOK_IDX) { const k = o.indexOf(b + ' '); if (k >= 0 && (k === 0 || /[\s(]/.test(o[k - 1]))) { o = o.slice(0, k) + BOOKS_EN[i] + o.slice(k + b.length); break; } }
  return o.replace(/(\d+),(\d+)/g, '$1:$2').replace(/^nach /, 'after ').replace(/^vgl\. /, 'cf. ')
    .replace('Teresa von Ávila', 'Teresa of Ávila').replace('Augustinus', 'Augustine').replace('Niklaus von Flüe', 'Nicholas of Flüe').replace(' zugeschrieben', ' (attributed)').replace('(Luther 1912)', '(KJV)').replace('Alter Haussegen', 'Old house blessing');
}const SHORT = ["1Mo", "2Mo", "3Mo", "4Mo", "5Mo", "Jos", "Ri", "Rut", "1Sam", "2Sam", "1Kön", "2Kön", "1Chr", "2Chr", "Esr", "Neh", "Est", "Hi", "Ps", "Spr", "Pred", "Hld", "Jes", "Jer", "Klgl", "Hes", "Dan", "Hos", "Joel", "Am", "Obd", "Jona", "Mi", "Nah", "Hab", "Zef", "Hag", "Sach", "Mal", "Mt", "Mk", "Lk", "Joh", "Apg", "Röm", "1Kor", "2Kor", "Gal", "Eph", "Phil", "Kol", "1Thess", "2Thess", "1Tim", "2Tim", "Tit", "Phlm", "Hebr", "Jak", "1Petr", "2Petr", "1Joh", "2Joh", "3Joh", "Jud", "Offb"];
const BOOKS_DE = BOOKS.slice();
if (EN_MODE) BOOKS.splice(0, 66, ...BOOKS_EN);
const TRANSLATIONS = { de: 'Luther 1912', elb: 'Elberfelder 1905', sch: 'Schlachter 1951', en: 'King James', web: 'World English Bible', asv: 'American Standard 1901', dby: 'Darby 1889' };
const TR_SHORT = { de: 'LU12', elb: 'ELB', sch: 'SCH', en: 'KJV', web: 'WEB', asv: 'ASV', dby: 'DBY' };
const TR_DE = ['de', 'elb', 'sch'];
// Urheberrechtlich geschützt: werden nicht mitgeliefert, sondern beim offiziellen Anbieter geöffnet
const TR_ONLINE = { lu17: ['Luther 2017', 'LUT', '© Deutsche Bibelgesellschaft'], slt: ['Schlachter 2000', 'SLT', '© Genfer Bibelgesellschaft'] };
// v2.8: Verszählung. Die deutsche Bibel zählt manche Kapitel anders als die englische (z. B. Überschriften der Psalmen als Vers 1).
// Unsere Texte „de“ und „elb“ liegen in englischer Zählung vor, „sch“ in deutscher. Hier wird umgerechnet, damit jede Stelle stimmt.
const SHIFT = {"1:32":1,"2:8":-4,"2:22":-1,"3:6":-7,"4:17":15,"4:30":1,"5:13":1,"5:23":1,"5:29":-1,"9:24":1,"10:19":1,"11:5":14,"12:12":1,"13:6":-15,"14:2":-1,"14:14":-1,"16:4":-6,"16:10":1,"18:41":-8,"19:3":1,"19:4":1,"19:5":1,"19:6":1,"19:7":1,"19:8":1,"19:9":1,"19:12":1,"19:18":1,"19:19":1,"19:20":1,"19:21":1,"19:22":1,"19:30":1,"19:31":1,"19:34":1,"19:36":1,"19:38":1,"19:39":1,"19:40":1,"19:41":1,"19:42":1,"19:44":1,"19:45":1,"19:46":1,"19:47":1,"19:48":1,"19:49":1,"19:51":2,"19:52":2,"19:53":1,"19:54":2,"19:55":1,"19:56":1,"19:57":1,"19:58":1,"19:59":1,"19:60":2,"19:61":1,"19:62":1,"19:63":1,"19:64":1,"19:65":1,"19:67":1,"19:68":1,"19:69":1,"19:70":1,"19:75":1,"19:76":1,"19:77":1,"19:80":1,"19:81":1,"19:83":1,"19:84":1,"19:85":1,"19:88":1,"19:89":1,"19:92":1,"19:102":1,"19:108":1,"19:140":1,"19:142":1,"21:5":-1,"22:7":1,"23:9":-1,"24:9":-1,"26:21":5,"27:4":-3,"27:6":1,"28:2":2,"28:12":1,"28:13":-1,"28:14":1,"32:2":1,"33:5":-1,"34:2":1,"38:2":4,"19:13":1};
const shiftOf = (b, c) => SHIFT[b + ':' + c] || 0;
// Stelle in der Schreibweise der App (deutsch/englisch) → Platz im geladenen Text (1 = erster Eintrag)
function versePos(tr, b, c, v) { if (!v) return null; const s = shiftOf(b, c), native = tr === 'sch'; return Math.max(1, EN_MODE ? (native ? v + s : v) : (native ? v : v - s)); }
const kjvPos = (tr, b, c, v) => tr === 'sch' ? v + shiftOf(b, c) : v;
// Platz im Text → angezeigte Versnummer
function verseNo(tr, b, c, i) { if (tr !== 'de' && tr !== 'elb') return i; const s = shiftOf(b, c), n = i + s; return i === 1 && s > 0 && b === 19 ? '1–' + n : n > 0 ? n : '•'; }
const ACCENTS = { gold: '#E6BE85', salbei: '#9CC5A1', lavendel: '#B8A8F0', rose: '#F0A6B5', himmel: '#8CC8F0', glut: '#F0A070',
  purpur: '#C59BF5', tuerkis: '#6FD6CF', smaragd: '#7FD8A8', rubin: '#F08AA4', kupfer: '#E8A877', silber: '#C9CFDA' };
const ACCENT_NAMES = { gold: 'Gold', salbei: 'Salbei', lavendel: 'Lavendel', rose: 'Rosé', himmel: 'Himmel', glut: 'Glut',
  purpur: 'Purpur', tuerkis: 'Türkis', smaragd: 'Smaragd', rubin: 'Rubin', kupfer: 'Kupfer', silber: 'Silber' };
const CATS = {
  morgen: ['Morgen', '#E6BE85', 'Für den Start in den Tag'], mittag: ['Mittag', '#E3A66A', 'Kurz innehalten'],
  abend: ['Abend', '#9EA7E8', 'Den Tag in Gottes Hand legen'], tisch: ['Tischgebete', '#A7C4B5', 'Vor und nach dem Essen'],
  sorgen: ['Sorgen', '#E3A6A6', 'Wenn das Herz schwer ist'], krank: ['Krankheit', '#9AD3D3', 'Für Kranke und Heilung'],
  trauer: ['Trauer', '#B5B9D9', 'Trost im Verlust'], kraft: ['Kraft', '#E6BE85', 'Mut und Stärke'],
  vergebung: ['Vergebung', '#C5A7E8', 'Schuld loslassen'], dank: ['Dank', '#F0C98A', 'Danke sagen'],
  grund: ['Grundgebete', '#D9C3A0', 'Vaterunser, Glaubensbekenntnis …'], andere: ['Weitere', '#A8B8D0', 'Frieden, Segen …']
};
const SECTIONS = [['Durch den Tag', ['morgen', 'mittag', 'abend', 'tisch']], ['Anliegen', ['sorgen', 'krank', 'trauer', 'kraft', 'vergebung']], ['Lob & Glaube', ['dank', 'grund', 'andere']]];
const THEMES = { glaube: 'Glaube', hoffnung: 'Hoffnung', liebe: 'Liebe', mut: 'Mut', trost: 'Trost', gebet: 'Gebet', alltag: 'Alltag' };

const cache = {};
async function load(name) {
  if (!cache[name]) {
    const file = EN_MODE && name === 'app_content' ? 'app_content_en' : name;
    cache[name] = fetch('data/' + file + '.json').then(r => r.json()).then(d => {
      if (!EN_MODE) return d;
      if (name === 'prayers') return d.map(p => ({ ...p, t_de: p.t_en || p.t_de, de: p.en || p.de, s_de: p.s_en || p.s_de }));
      if (name === 'sayings') return d.map(s => ({ ...s, de: s.en || s.de, src: s.src_en || refEn(s.src) }));
      return d;
    });
  }
  return cache[name];
}
// Jede Bibel belegt rund 10 MB – nur die zwei zuletzt benutzten bleiben im Speicher
let bibleUsed = [];
async function bible(tr) {
  bibleUsed = [tr, ...bibleUsed.filter(x => x !== tr)]; bibleUsed.splice(2).forEach(x => delete cache['bible_' + x]);
  const d = await load('bible_' + tr); return d.books;
}

// ---------- Schriften (alle kostenlos) ----------
const FONTS = {
  system: { n: 'Systemschrift', css: '"Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif' },
  serif: { n: 'Klassisch (Serif)', css: 'Georgia, "Times New Roman", serif' },
  lora: { n: 'Lora', css: '"Lora", Georgia, serif' }, merriweather: { n: 'Merriweather', css: '"Merriweather", Georgia, serif' },
  playfair: { n: 'Playfair Display', css: '"Playfair Display", Georgia, serif' }, garamond: { n: 'EB Garamond', css: '"Eb Garamond", Georgia, serif' },
  cormorant: { n: 'Cormorant', css: '"Cormorant Garamond", Georgia, serif', boost: 1.1 }, cinzel: { n: 'Cinzel (Inschrift)', css: '"Cinzel", Georgia, serif' },
  crimson: { n: 'Crimson', css: '"Crimson Text", Georgia, serif', boost: 1.05 }, baskerville: { n: 'Libre Baskerville', css: '"Libre Baskerville", Georgia, serif' },
  nunito: { n: 'Nunito (rund)', css: '"Nunito", system-ui, sans-serif' }, quicksand: { n: 'Quicksand', css: '"Quicksand", system-ui, sans-serif' },
  montserrat: { n: 'Montserrat', css: '"Montserrat", system-ui, sans-serif' },
  dancing: { n: 'Dancing Script (Schreibschrift)', css: '"Dancing Script", cursive', boost: 1.15 }, vibes: { n: 'Great Vibes (Schreibschrift)', css: '"Great Vibes", cursive', boost: 1.3 },
  caveat: { n: 'Caveat (Handschrift)', css: '"Caveat", cursive', boost: 1.2 }, satisfy: { n: 'Satisfy (Schreibschrift)', css: '"Satisfy", cursive', boost: 1.1 },
  pacifico: { n: 'Pacifico', css: '"Pacifico", cursive' }
};

// ---------- Icons ----------
const I = {
  tier: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"><ellipse cx="6" cy="11" rx="1.9" ry="2.500"/><ellipse cx="10" cy="6.500" rx="1.900" ry="2.700"/><ellipse cx="14.500" cy="6.500" rx="1.900" ry="2.700"/><ellipse cx="18.300" cy="11" rx="1.900" ry="2.500"/><path d="M12.200 11.500c-2.700 0-5.200 3.200-5.200 5.600 0 1.700 1.200 2.500 2.600 2.300 1-.1 1.700-.5 2.600-.5s1.600.4 2.600.5c1.400.2 2.600-.6 2.600-2.300 0-2.400-2.500-5.600-5.200-5.600z"/></svg>',
  toene: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M4 10v4M8 6.500v11M12 3.500v17M16 7.500v9M20 10.500v3"/></svg>',
  heute: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>',
  bibel: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 4.5A2.5 2.5 0 0 1 6.5 2H20v17H6.5A2.5 2.5 0 0 0 4 21.5z"/><path d="M4 21.5A2.5 2.5 0 0 1 6.5 19H20v3H6.5"/><path d="M12 6v8M9 9h6"/></svg>',
  beten: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3 9 12l-3 3v6M12 3l3 9 3 3v6"/><path d="M12 3v11"/></svg>',
  sprueche: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M7 7h4v4c0 3-2 5-4 5M15 7h4v4c0 3-2 5-4 5"/></svg>',
  ki: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l1.8 4.6L18.5 9l-4.7 1.6L12 15l-1.8-4.4L5.5 9l4.7-1.4z"/><path d="M19 15l.8 2.2L22 18l-2.2.8L19 21l-.8-2.2L16 18l2.2-.8z"/></svg>',
  mehr: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/></svg>',
  kalender: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><rect x="3" y="4.5" width="18" height="16.5" rx="3"/><path d="M3 9.5h18M8 2.5v4M16 2.5v4"/><circle cx="8" cy="14" r="1" fill="currentColor"/><circle cx="12" cy="14" r="1" fill="currentColor"/><circle cx="16" cy="14" r="1" fill="currentColor"/></svg>',
  wachsen: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 21v-9"/><path d="M12 12C12 7 8 5 4 5c0 5 3 7 8 7z"/><path d="M12 14c0-4 3-6 8-6 0 4-3 6-8 6z"/></svg>',
  wallpaper: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="3"/><circle cx="9" cy="9" r="2"/><path d="m21 15-5-5L5 21"/></svg>',
  cross: '<svg viewBox="0 0 24 24" width="18" height="18"><rect x="10.6" y="2" width="2.8" height="20" rx="1" fill="var(--gold)"/><rect x="5" y="7" width="14" height="2.8" rx="1" fill="var(--gold)"/></svg>'
};

// ---------- Kirchenjahr (nächstes Fest) ----------
function easter(y) { const a = y % 19, b = Math.floor(y / 100), c = y % 100, d = Math.floor(b / 4), e = b % 4, f = Math.floor((b + 8) / 25), g = Math.floor((b - f + 1) / 3), h = (19 * a + b - d - g + 15) % 30, i = Math.floor(c / 4), k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7, m = Math.floor((a + 11 * h + 22 * l) / 451), mo = Math.floor((h + l - 7 * m + 114) / 31), da = ((h + l - 7 * m + 114) % 31) + 1; return new Date(y, mo - 1, da); }
const addDays = (d, n) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + n);
function feasts(y) {
  const e = easter(y), xmas = new Date(y, 11, 25), adv4 = addDays(xmas, -(xmas.getDay() || 7));
  return [[new Date(y, 0, 1), 'Neujahr'], [new Date(y, 0, 6), 'Epiphanias'], [addDays(e, -46), 'Aschermittwoch'], [addDays(e, -7), 'Palmsonntag'],
    [addDays(e, -3), 'Gründonnerstag'], [addDays(e, -2), 'Karfreitag'], [e, 'Ostern'], [addDays(e, 39), 'Christi Himmelfahrt'], [addDays(e, 49), 'Pfingsten'],
    [addDays(e, 56), 'Trinitatis'], [new Date(y, 9, 31), 'Reformationstag'], [addDays(adv4, -21), '1. Advent'], [addDays(adv4, -14), '2. Advent'],
    [addDays(adv4, -7), '3. Advent'], [adv4, '4. Advent'], [new Date(y, 11, 24), 'Heiligabend'], [xmas, 'Weihnachten'], [new Date(y, 11, 26), '2. Weihnachtstag'], [new Date(y, 11, 31), 'Silvester']];
}
function nextFeast(now = new Date()) {
  const t = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const all = [...feasts(t.getFullYear()), ...feasts(t.getFullYear() + 1)].sort((a, b) => a[0] - b[0]);
  const f = all.find(x => x[0] >= t); const days = Math.round((f[0] - t) / 864e5);
  return { name: f[1], days, text: days === 0 ? 'heute' : days === 1 ? 'morgen' : `in ${days} Tagen` };
}

// ---------- Vers des Tages ----------
const dayIndex = (d = new Date()) => Math.floor((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(d.getFullYear(), 0, 0)) / 864e5);
const cleanPsalm = t => t.replace(/^(Ein Psalm Davids|Ein Psalm|Ein Lied|Ein Gebet)[^.]*\.\s*/, '');
async function dailyVerse(offset = 0) {
  const list = await load('daily_verses');
  const v = list[(dayIndex() + offset) % list.length];
  return { text: cleanPsalm(EN_MODE ? (v.text_en || v.text_de) : v.text_de), ref: `${BOOKS[v.b - 1]} ${v.c}${EN_MODE ? ':' : ','}${EN_MODE ? v.v : v.v + shiftOf(v.b, v.c)}`, b: v.b, c: v.c, v: v.v };
}

// ---------- Darstellung anwenden ----------
function applyLook() {
  const r = document.documentElement;
  r.dataset.theme = S.theme;
  r.dataset.glass = S.glass ? '1' : '0';
  const col = ACCENTS[S.accent] || ACCENTS.gold;
  if (S.theme === 'light') { r.style.setProperty('--gold', shade(col, -0.35)); r.style.setProperty('--on-gold', '#fff'); }
  else { r.style.setProperty('--gold', col); r.style.setProperty('--on-gold', '#1E1608'); }
  // ganze Optik in der Akzentfarbe einfärben (Hintergrund, Karten, Leiste)
  const tintVars = ['--bg', '--bg2', '--card', '--card-solid', '--side'];
  r.dataset.tinted = S.accent === 'gold' ? '0' : '1';
  if (S.accent === 'gold' || !ACCENTS[S.accent]) tintVars.forEach(v => r.style.removeProperty(v));
  else if (S.theme === 'light') {
    r.style.setProperty('--bg', mix('#F7F6F3', col, .14)); r.style.setProperty('--bg2', mix('#EFEDE8', col, .22));
    r.style.setProperty('--card-solid', mix('#FFFFFF', col, .06)); r.style.setProperty('--card', hexA(mix('#FFFFFF', col, .06), .8)); r.style.setProperty('--side', hexA(mix('#FFFFFF', col, .1), .75));
  } else {
    r.style.setProperty('--bg', mix('#0C0E14', col, .07)); r.style.setProperty('--bg2', mix('#151925', col, .16));
    r.style.setProperty('--card-solid', mix('#1A1E29', col, .1)); r.style.setProperty('--card', hexA(mix('#1A1E29', col, .1), .74)); r.style.setProperty('--side', hexA(mix('#181C27', col, .14), .8));
  }
  r.style.setProperty('--fs', S.fs);
  const ff = FONTS[S.font]; r.style.setProperty('--sans', ff ? ff.css : FONTS.system.css);
  const bf = FONTS[S.bibleFont]; r.style.setProperty('--bible-font', bf ? bf.css : FONTS.serif.css);
  r.style.setProperty('--font-boost', ff && ff.boost ? ff.boost : 1);
  r.style.setProperty('--bible-fs', S.bibleFs);
}
function mix(a, b, t) { const p = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16)); const A = p(a), B = p(b); return '#' + A.map((x, i) => Math.round(x + (B[i] - x) * t).toString(16).padStart(2, '0')).join(''); }
function hexA(h, al) { const n = parseInt(h.slice(1), 16); return `rgba(${n >> 16},${(n >> 8) & 255},${n & 255},${al})`; }
function shade(hex, p) { const n = parseInt(hex.slice(1), 16); let r = n >> 16, g = (n >> 8) & 255, b = n & 255; const f = x => Math.round(Math.max(0, Math.min(255, x + (p < 0 ? x * p : (255 - x) * p)))); return '#' + [f(r), f(g), f(b)].map(x => x.toString(16).padStart(2, '0')).join(''); }
function toast(msg) { const t = $('#toast'); t.textContent = msg; t.hidden = false; clearTimeout(toast.t); toast.t = setTimeout(() => t.hidden = true, 2200); }

// ---------- Navigation ----------
const TABS = [['heute', 'Heute'], ['bibel', 'Bibel'], ['kalender', 'Kalender'], ['beten', 'Beten'], ['wachsen', 'Wachsen'], ['ki', 'Bibel-KI'], ['tier', 'Tiere'], ['mehr', 'Mehr']];
const MOBILE_TABS = ['heute', 'bibel', 'kalender', 'beten', 'wachsen', 'tier', 'mehr'];
const MORE_TABS = ['ki', 'sprueche', 'wallpaper', 'widgets', 'studio', 'symbole', 'toene'];
let tab = 'heute';
const wide = () => window.matchMedia('(min-width: 900px)').matches;
function renderNav() {
  const items = TABS.filter(([k]) => wide() || MOBILE_TABS.includes(k));
  $('#nav').innerHTML = `<div class="nav-head">${I.cross}<span>Bibel &amp; Verse</span></div>` +
    items.map(([k, n]) => `<button class="nav-item ${tab === k || (k === 'mehr' && MORE_TABS.includes(tab)) ? 'on' : ''}" data-tab="${k}">${I[k]}<span>${n}</span></button>`).join('');
}
const navHist = [], navTop = {};
let backing = false;
function go(t, opts, fromBack) {
  if (tab) navTop[tab] = $('#main').scrollTop;
  if (backing && !fromBack) { const i = navHist.lastIndexOf(t); if (i >= 0) navHist.length = i; } // „Zurück“ legt keinen neuen Eintrag an
  else if (!fromBack && tab && tab !== t) { navHist.push(tab); if (navHist.length > 30) navHist.shift(); }
  tab = t; renderNav(); $('#main').scrollTop = 0;
  // Wer schnell weitertippt, darf nicht von einer langsameren Seite überschrieben werden
  const no = navNo = navNo + 1; navOpts = opts;
  Promise.resolve((PAGES[t] || PAGES.heute)(opts)).then(() => { if (no !== navNo && tab !== t) return (PAGES[tab] || PAGES.heute)(navOpts); if (no !== navNo) return; const b = document.querySelector('#main #back'), prev = navHist[navHist.length - 1];
    if (b && prev && t !== 'mehr') { b.dataset.root = '1'; const n = (TABS.find(x => x[0] === prev) || MORE_NAMES.find(x => x[0] === prev) || [])[1]; if (n) b.textContent = '‹ ' + n; }
    if (fromBack && navTop[t]) $('#main').scrollTop = navTop[t]; }); }
const MORE_NAMES = [['sprueche', 'Sprüche'], ['wallpaper', 'Wallpaper']];
// Zurück führt immer dorthin, woher man kam (zum Beispiel in die Einstellungen), nicht auf die Startseite
document.addEventListener('click', e => { const b = e.target.closest('#main #back'); if (!b) return; if (b.dataset.root && navHist.length) { e.preventDefault(); e.stopImmediatePropagation(); go(navHist.pop(), undefined, true); return; } backing = true; setTimeout(() => backing = false, 0); }, true);
// Zurück-Taste am Android-Handy (true = in der App erledigt)
window.appBack = () => { const s = document.querySelector('#wkScreen'); if (s) return true; if (document.querySelector('#kiPanel.open')) { closeKiPanel(); return true; } if (goBack()) return true; if (tab !== 'heute') { go('heute', undefined, true); return true; } return false; };
var navNo = 0, navOpts;
document.addEventListener('click', e => {
  const n = e.target.closest('[data-tab]'); if (n) { go(n.dataset.tab); return; }
  const a = e.target.closest('a[href^="http"]');
  if (a) {
    e.preventDefault();
    // Bibelstellen-Links (z. B. von der KI) öffnen direkt in der App-Bibel, nicht im Browser
    const ref = /bibleserver\.com/.test(a.href) ? linkPassage(a.href, a.textContent) : null;
    if (ref && typeof showPassage === 'function') { showPassage(ref); return; }
    if (DESK) DESK.open(a.href); else window.open(a.href, '_blank');
  }
});
window.addEventListener('resize', () => { renderNav(); });
// Zurück: Esc, Maus-Zurück-Taste, Alt+← (vor allem für PC/Mac)
function goBack() {
  if (document.documentElement.classList.contains('widget') && DESK) { DESK.win('full'); return true; }
  if (!$('#sheet').hidden) { closeSheet(); return true; }
  if ($('#tnFull')) { closeTonePlayer(); return true; }
  const b = document.querySelector('#main #back, #main #backRead');
  if (b) { b.click(); return true; }
  if (navHist.length) { go(navHist.pop(), undefined, true); return true; }
  return false;
}
function canGoBack() { return !$('#sheet').hidden || !!document.querySelector('#main #back, #main #backRead') || navHist.length > 0; }
document.addEventListener('DOMContentLoaded', () => {
  const tb = $('#tbBack'); if (!tb) return;
  tb.onclick = () => goBack();
  const upd = () => tb.classList.toggle('off', !canGoBack());
  new MutationObserver(upd).observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['hidden'] }); upd();
});
document.addEventListener('keydown', e => {
  const typing = /INPUT|TEXTAREA|SELECT/.test(document.activeElement?.tagName || '');
  if (e.key === 'Escape' || (e.altKey && e.key === 'ArrowLeft') || (e.key === 'Backspace' && !typing)) { if (goBack()) e.preventDefault(); }
});
window.addEventListener('mouseup', e => { if (e.button === 3) { e.preventDefault(); goBack(); } });

// ---------- Sheet ----------
function sheet(html) { $('#sheet .sheet-body').innerHTML = html; $('#sheet').hidden = false; $('#sheet .sheet-card').scrollTop = 0; }
function closeSheet() { $('#sheet').hidden = true; }
$('#sheet').addEventListener('click', e => { if (e.target.id === 'sheet' || e.target.closest('.sheet-close')) closeSheet(); });

const PAGES = {};

// ---------- HEUTE ----------
PAGES.heute = async () => {
  const now = new Date();
  const h = now.getHours();
  const greet = h < 11 ? 'Guten Morgen' : h < 17 ? 'Schönen Tag' : 'Guten Abend';
  const date = now.toLocaleDateString(LOCALE(), { weekday: 'long', day: 'numeric', month: 'long' });
  const [v, prayers, sayings] = await Promise.all([dailyVerse(), load('prayers'), load('sayings')]);
  const cat = h < 11 ? 'morgen' : h < 15 ? 'mittag' : 'abend';
  const pl = prayers.filter(p => p.cat === cat); const p = pl[dayIndex() % pl.length];
  const s = sayings[dayIndex() % sayings.length];
  const f = nextFeast();
  $('#main').innerHTML = `<div class="page">
    <p class="sub" style="margin:0">${esc(date)}</p>
    <h1>${greet}</h1>
    <div class="card hero" style="margin-top:14px">
      <div class="eyebrow">Vers des Tages</div>
      <div class="text">${esc(v.text)}</div>
      <div class="row" style="justify-content:space-between"><span class="hero-ref ref">${esc(v.ref)} · ${EN_MODE ? 'King James Version' : 'Luther 1912'}</span>
      <button class="btn small ghost" id="openVerse">Im Kontext lesen</button></div>
    </div>
    <div class="grid2" style="margin-top:12px">
      <div class="card"><div class="eyebrow">Nächstes Fest</div><div style="font-family:var(--serif);font-size:1.2em;margin-top:8px">${esc(f.name)}</div><div class="muted" style="font-size:.85em">${f.text}</div></div>
      <div class="card"><div class="eyebrow">Gebet für jetzt</div><div style="font-weight:600;margin-top:8px">${esc(p.t_de)}</div><button class="btn small ghost" style="margin-top:8px" id="openPrayer">Beten</button></div>
    </div>
    <div class="card" style="margin-top:12px;cursor:pointer" id="kiCard">
      <div class="row"><div style="width:44px;height:44px;border-radius:14px;background:color-mix(in srgb,var(--gold) 22%,transparent);display:grid;place-items:center;color:var(--gold)">${I.ki}</div>
      <div style="flex:1"><b>Bibel-KI</b><div class="muted" style="font-size:.85em">Frag mich etwas zur Bibel, zum Glauben oder zu deinen Sorgen</div></div><span class="chev">›</span></div>
    </div>
    <h2>Spruch des Tages</h2>
    <div class="card"><div style="font-family:var(--serif);font-size:1.1em;line-height:1.5">${EN_MODE ? '“' : '„'}${esc(s.de)}“</div>${findPassage(s.src) ? `<button class="src-link read-btn" style="margin-top:8px" data-ref='${JSON.stringify(findPassage(s.src))}'>📖 ${esc(s.src)} ›</button>` : `<div class="muted" style="font-size:.82em;margin-top:8px">— ${esc(s.src)}</div>`}</div>
  </div>`;
  $('#openVerse').onclick = () => go('bibel', { b: v.b, c: v.c, v: kjvPos(S.tr, v.b, v.c, v.v) });
  $('#openPrayer').onclick = () => showPrayer(p);
  $('#kiCard').onclick = () => go('ki');
};

// ---------- BIBEL ----------
function fold(s) { return s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/ß/g, 'ss'); }
function linkPassage(href, label) {
  const tryRef = t => { if (!t) return null; t = t.split(/[-–]/)[0].replace(/([A-Za-zÄÖÜäöüß])(\d)/g, '$1 $2'); return parseRef(t); };
  let last = ''; try { last = decodeURIComponent(href.split('/').pop()).replace(/\+/g, ' '); } catch (_) {}
  return tryRef(label) || tryRef(last) || null;
}
function parseRef(q) {
  const m = q.trim().match(/^([1-5]?\.?\s?[A-Za-zÄÖÜäöüß.\s]+?)\s*(\d+)\s*(?:[,:]\s*(\d+))?(?:\s*[-–]\s*\d+)?\s*$/);
  if (!m) return null;
  const name = fold(m[1]).replace(/[\s.]/g, ''); if (name.length < 2) return null;
  for (let i = 0; i < 66; i++) {
    for (const n of [BOOKS[i], BOOKS_EN[i], SHORT[i]]) {
      const bn = fold(n).replace(/[\s.]/g, '');
      if (bn === name || (name.length >= 3 && bn.startsWith(name))) return { b: i + 1, c: +m[2], v: m[3] ? +m[3] : null };
    }
  }
  return null;
}
async function search(q, tr) {
  const words = fold(q).split(/\s+/).filter(w => w.length > 1); if (!words.length) return [];
  const books = await bible(tr); const hits = [];
  for (let b = 0; b < books.length && hits.length < 200; b++)
    for (let c = 0; c < books[b].length && hits.length < 200; c++)
      for (let v = 0; v < books[b][c].length; v++) {
        const t = books[b][c][v], f = fold(t);
        if (words.every(w => f.includes(w))) { hits.push({ b: b + 1, c: c + 1, v: v + 1, t }); if (hits.length >= 200) break; }
      }
  return hits;
}
function highlight(t, q) {
  let h = esc(t); const ws = q.split(/\s+/).filter(w => w.length > 1);
  for (const w of ws) { try { h = h.replace(new RegExp('(' + w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ')', 'gi'), '<mark>$1</mark>'); } catch {} }
  return h;
}
PAGES.bibel = async (opts = {}) => {
  if (opts.b) { S.pos = { b: opts.b, c: opts.c }; store.set('pos', S.pos); }
  const { b, c } = S.pos;
  $('#main').innerHTML = `<div class="page"><div class="bible-head">
      <div class="row" style="justify-content:space-between">
        <button id="pickBook" style="font-size:1.6em;font-weight:700;font-family:var(--serif)">${BOOKS[b - 1]} ${c} <span class="muted" style="font-size:.6em">▾</span></button>
        <select id="tr" class="chip" style="border:0;appearance:none;cursor:pointer">${[['Deutsch', TR_DE], ['English', Object.keys(TRANSLATIONS).filter(k => !TR_DE.includes(k))]].map(([g, ks]) => `<optgroup label="${g}">${ks.map(k => `<option value="${k}" ${k === S.tr ? 'selected' : ''}>${TRANSLATIONS[k]}</option>`).join('')}</optgroup>`).join('')}</select>
      </div>
      <div class="row" style="margin-top:10px"><input id="q" class="field" placeholder="Suchen: „Joh 3,16“, „Psalm 23“ oder Wörter wie „Licht Welt“" enterkeyhint="search"></div>
    </div>
    <div id="bibleBody"><div class="muted">Lade …</div></div></div>`;
  $('#tr').insertAdjacentHTML('beforeend', `<optgroup label="Online">${Object.entries(TR_ONLINE).map(([k, v]) => `<option value="${k}" ${S.trOn === k ? 'selected' : ''}>${v[0]} · online</option>`).join('')}</optgroup>`);
  $('#tr').onchange = e => { S.trOn = TR_ONLINE[e.target.value] ? e.target.value : ''; store.set('trOn', S.trOn); if (S.trOn) return PAGES.bibel(); S.tr = e.target.value; store.set('tr', S.tr); store.set('trManual', true); PAGES.bibel(); };
  $('#pickBook').onclick = pickBook;
  $('#q').onkeydown = async e => {
    if (e.key !== 'Enter') return;
    const q = e.target.value.trim(); if (!q) return; e.target.blur();
    const ref = parseRef(q);
    if (ref) { PAGES.bibel({ b: ref.b, c: ref.c, v: versePos(S.tr, ref.b, ref.c, ref.v) }); return; }
    $('#bibleBody').innerHTML = '<div class="muted">Suche …</div>';
    const hits = await search(q, S.tr);
    $('#bibleBody').innerHTML = `<p class="sub">${hits.length >= 200 ? 'Über 200' : hits.length} Treffer für „${esc(q)}“ <button class="btn small ghost" id="backRead">Zurück zum Lesen</button></p>` +
      (hits.length ? hits.map(h => `<button class="hit" data-b="${h.b}" data-c="${h.c}" data-v="${h.v}"><b>${BOOKS[h.b - 1]} ${h.c}${EN_MODE ? ':' : ','}${verseNo(S.tr, h.b, h.c, h.v)}</b><div>${highlight(h.t, q)}</div></button>`).join('') : '<div class="card muted">Nichts gefunden. Tipp: weniger oder andere Wörter versuchen.</div>');
    $('#backRead').onclick = () => PAGES.bibel();
    document.querySelectorAll('.hit').forEach(x => x.onclick = () => PAGES.bibel({ b: +x.dataset.b, c: +x.dataset.c, v: +x.dataset.v }));
  };
  const books = await bible(S.tr);
  const ch = books[b - 1][c - 1] || [];
  const maxC = books[b - 1].length;
  const nav = () => { $('#prevC').onclick = () => { if (c > 1) PAGES.bibel({ b, c: c - 1 }); else if (b > 1) PAGES.bibel({ b: b - 1, c: books[b - 2].length }); };
    $('#nextC').onclick = () => { if (c < maxC) PAGES.bibel({ b, c: c + 1 }); else if (b < 66) PAGES.bibel({ b: b + 1, c: 1 }); }; };
  if (TR_ONLINE[S.trOn]) {
    const [n, code, own] = TR_ONLINE[S.trOn], url = `https://www.bibleserver.com/${code}/${encodeURIComponent((BOOKS_DE[b - 1] + c).replace(/ /g, ''))}`;
    $('#bibleBody').innerHTML = `<div class="card" style="text-align:center;padding:28px 20px"><div class="eyebrow">${n} · online</div><h1 style="margin:8px 0 6px;font-family:var(--serif)">${BOOKS[b - 1]} ${c}</h1><p class="muted" style="margin:0 0 18px">${EN_MODE ? 'This translation is protected by copyright, so it opens on bibleserver.com (internet needed).' : 'Diese Übersetzung ist urheberrechtlich geschützt. Sie öffnet sich deshalb auf bibleserver.com (Internet nötig).'}</p><button class="btn full" id="readOnline">📖 ${EN_MODE ? 'Read now' : 'Jetzt lesen'}</button><p class="fine">${own}</p></div>
      <div class="row" style="justify-content:space-between;margin-top:18px"><button class="btn ghost" id="prevC" ${b === 1 && c === 1 ? 'disabled style="opacity:.3"' : ''}>‹ Zurück</button><button class="btn ghost" id="nextC" ${b === 66 && c === maxC ? 'disabled style="opacity:.3"' : ''}>Weiter ›</button></div>`;
    $('#readOnline').onclick = () => { if (DESK && DESK.bible) DESK.bible(url); else if (DESK) DESK.open(url); else window.open(url, '_blank'); }; nav(); $('#main').scrollTop = 0; return;
  }
  $('#bibleBody').innerHTML = `<div class="verses">${ch.map((t, i) => `<p id="v${i + 1}" class="${opts.v === i + 1 ? 'hl' : ''}"><sup>${verseNo(S.tr, b, c, i + 1)}</sup>${esc(cleanBibleText(t))}</p>`).join('')}</div>
    <div class="row" style="justify-content:space-between;margin-top:18px">
      <button class="btn ghost" id="prevC" ${b === 1 && c === 1 ? 'disabled style="opacity:.3"' : ''}>‹ Zurück</button>
      <span class="muted" style="font-size:.8em">${TRANSLATIONS[S.tr]}</span>
      <button class="btn ghost" id="nextC" ${b === 66 && c === maxC ? 'disabled style="opacity:.3"' : ''}>Weiter ›</button></div>`;
  nav();
  if (window.Game) Game.count('read', 'read.' + b + '.' + c);
  if (opts.v) setTimeout(() => { const el = $('#v' + opts.v); if (el) el.scrollIntoView({ block: 'center' }); }, 60);
  else $('#main').scrollTop = 0;
};
const cleanBibleText = t => t.replace(/\s+/g, ' ').replace(/([a-zäöüß])-(und|oder) /g, '$1- $2 ').trim();
async function pickBook() {
  const books = await bible(S.tr);
  const part = (a, z) => BOOKS.slice(a, z).map((n, i) => `<button data-book="${a + i + 1}">${n}</button>`).join('');
  sheet(`<h1 style="margin-top:0">Buch wählen</h1><h2>Altes Testament</h2><div class="book-grid">${part(0, 39)}</div><h2>Neues Testament</h2><div class="book-grid">${part(39, 66)}</div>`);
  document.querySelectorAll('[data-book]').forEach(x => x.onclick = () => {
    const bk = +x.dataset.book, n = books[bk - 1].length;
    sheet(`<h1 style="margin-top:0">${BOOKS[bk - 1]}</h1><p class="sub">Kapitel wählen</p><div class="chap-grid">${Array.from({ length: n }, (_, i) => `<button data-ch="${i + 1}" class="${S.pos.b === bk && S.pos.c === i + 1 ? 'on' : ''}">${i + 1}</button>`).join('')}</div>`);
    document.querySelectorAll('[data-ch]').forEach(y => y.onclick = () => { closeSheet(); PAGES.bibel({ b: bk, c: +y.dataset.ch }); });
  });
}

// ---------- BETEN ----------
async function showPrayer(p) {
  sheet(`<div class="eyebrow">${esc((CATS[p.cat] || ['Gebet'])[0])}</div><h1 style="margin:8px 0 18px">${esc(p.t_de)}</h1>
    <div class="prayer-text">${esc(p.de)}</div>
    ${findPassage(p.s_de) ? readButton(p.s_de) : `<div class="source">📖 ${EN_MODE ? 'Source' : 'Quelle'}: ${esc(p.s_de)}</div>`}
    <div style="margin-top:18px">${holdButton('amen', `${EN_MODE ? 'Press and hold: Amen 🙏' : 'Gedrückt halten: Amen 🙏'} <span style="opacity:.75;font-size:.85em">+5</span>`, () => amenDone())}</div>`);
  const prayedKey = 'pray.' + p.id + '.' + (window.Game ? Game.today() : '');
  if (window.Game && Game.d.once[prayedKey]) { $('#amen').textContent = EN_MODE ? 'Amen 🙏 – prayer completed' : 'Amen 🙏 – Gebet abgeschlossen'; $('#amen').classList.add('ghost'); $('#amen').disabled = true; }
  else if (window.Game && Game.prayersFull()) { // 10 Gebete am Tag zählen
    const b = $('#amen'); b.disabled = true; b.textContent = EN_MODE ? `${Game.PRAYER_LIMIT} of ${Game.PRAYER_LIMIT} prayers today` : `${Game.PRAYER_LIMIT} von ${Game.PRAYER_LIMIT} Gebeten heute`; b.classList.add('ghost');
    $('#sheet .sheet-body').insertAdjacentHTML('afterbegin', tomorrowCard());
  }
  function amenDone() { const ok = window.Game && Game.award(5, prayedKey, 'pray'); const n = $('#prayCount'); if (n) n.textContent = Game.prayerNote(); closeSheet(); if (ok && Game.prayersFull()) setTimeout(() => sheet(`${tomorrowCard()}<button class="btn full" id="tmOk">Amen 🙏</button>`) || ($('#tmOk').onclick = closeSheet), 1500); else if (!ok) toast(EN_MODE ? 'Amen 🙏 – God bless you.' : 'Amen 🙏 – Gott segne dich.'); }
}
// Alle zehn Gebete geschafft: deutlich sagen, dass es morgen weitergeht
function tomorrowCard() { return `<div class="card tomorrow"><span>🌙</span><b>${EN_MODE ? 'All 10 prayers done today' : 'Alle 10 Gebete für heute geschafft'}</b><p>${EN_MODE ? 'Come back tomorrow: then your prayers count again and you collect new mustard seeds. You can of course keep praying today.' : 'Komm morgen wieder: Dann zählen deine Gebete neu und du sammelst wieder Senfkörner. Weiterbeten kannst du heute natürlich trotzdem.'}</p></div>`; }
PAGES.beten = async (opts = {}) => {
  const prayers = await load('prayers');
  if (opts.cat) {
    const list = prayers.filter(p => p.cat === opts.cat); const [n, , sub] = CATS[opts.cat];
    $('#main').innerHTML = `<div class="page"><button class="btn small ghost" id="back">‹ Beten</button><h1>${n}</h1><p class="sub">${sub} · ${list.length} Gebete</p>
      <div class="card">${list.map((p, i) => `<button class="list-item" data-i="${i}"><div class="grow"><b>${esc(p.t_de)}</b><small>${esc(p.s_de)}</small></div><span class="chev">›</span></button>`).join('')}</div></div>`;
    $('#back').onclick = () => PAGES.beten();
    document.querySelectorAll('[data-i]').forEach(x => x.onclick = () => showPrayer(list[+x.dataset.i]));
    return;
  }
  const quick = ['vaterunser', 'credo', 'luther_morgen', 'luther_abend', 'franziskus', 'gloria'].map(id => prayers.find(p => p.id === id)).filter(Boolean);
  $('#main').innerHTML = `<div class="page">
    <div class="row">${I.cross}<h1 style="margin:0">Beten</h1></div>
    <p class="verse-quote">„Betet ohne Unterlaß.“ – 1. Thessalonicher 5,17</p>
    <p class="muted" id="prayCount" style="font-size:.88em;margin:-4px 0 12px">${window.Game ? Game.prayerNote() : ''}</p>${window.Game && Game.prayersFull() ? tomorrowCard() : ''}
    <input id="pq" class="field" placeholder="Gebet suchen …">
    <div id="pres"></div>
    <div class="row" style="justify-content:space-between;align-items:center"><h2>Grundgebete</h2><div class="row" style="gap:6px"><button class="arrow-btn" id="qPrev" aria-label="${L('Zurück', 'Previous')}">‹</button><button class="arrow-btn" id="qNext" aria-label="${L('Weiter', 'Next')}">›</button></div></div>
    <div class="quick" id="quickRow">${quick.map(p => `<button data-q="${p.id}"><span class="gold">${I.bibel.replace('<svg', '<svg width="20" height="20"')}</span><b>${esc(p.t_de)}</b></button>`).join('')}</div>
    ${SECTIONS.map(([t, cats]) => `<h2>${t}</h2><div class="grid2">${cats.map(c => { const [n, tint, sub] = CATS[c]; const cnt = prayers.filter(p => p.cat === c).length; return `<button class="tile" style="--tint:${tint}" data-cat="${c}"><span class="dot" style="color:${tint}">✦</span><div><b>${n}</b><br><small>${sub} · ${cnt}</small></div></button>`; }).join('')}</div>`).join('')}
    <p class="fine">Alle Gebete sind echt und mit Quelle: Bibel (Luther 1912), Martin Luther, Augustinus, Teresa von Ávila, Niklaus von Flüe, Dietrich Bonhoeffer u. a.</p>
  </div>`;
  document.querySelectorAll('[data-q]').forEach(x => x.onclick = () => showPrayer(prayers.find(p => p.id === x.dataset.q)));
  const qr = $('#quickRow'), qUpd = () => { $('#qPrev').disabled = qr.scrollLeft < 4; $('#qNext').disabled = qr.scrollLeft + qr.clientWidth >= qr.scrollWidth - 4; };
  $('#qPrev').onclick = () => qr.scrollBy({ left: -qr.clientWidth * 0.8, behavior: 'smooth' });
  $('#qNext').onclick = () => qr.scrollBy({ left: qr.clientWidth * 0.8, behavior: 'smooth' });
  qr.addEventListener('scroll', qUpd); qr.addEventListener('wheel', e => { const atEnd = e.deltaY > 0 ? qr.scrollLeft + qr.clientWidth >= qr.scrollWidth - 2 : qr.scrollLeft <= 0; if (Math.abs(e.deltaY) > Math.abs(e.deltaX) && !atEnd) { qr.scrollLeft += e.deltaY; e.preventDefault(); } }, { passive: false }); setTimeout(qUpd, 50);
  document.querySelectorAll('[data-cat]').forEach(x => x.onclick = () => PAGES.beten({ cat: x.dataset.cat }));
  $('#pq').oninput = e => {
    const q = fold(e.target.value.trim());
    if (q.length < 2) { $('#pres').innerHTML = ''; return; }
    const res = prayers.filter(p => fold(p.t_de + ' ' + p.de).includes(q)).slice(0, 20);
    $('#pres').innerHTML = `<div class="card" style="margin-top:10px">${res.length ? res.map(p => `<button class="list-item" data-pid="${p.id}"><div class="grow"><b>${esc(p.t_de)}</b><small>${esc(p.s_de)}</small></div></button>`).join('') : '<span class="muted">Nichts gefunden</span>'}</div>`;
    document.querySelectorAll('[data-pid]').forEach(x => x.onclick = () => showPrayer(prayers.find(p => p.id === x.dataset.pid)));
  };
};

// ---------- SPRÜCHE ----------
PAGES.sprueche = async (opts = {}) => {
  const all = await load('sayings'); const th = opts.theme || 'alle';
  const list = th === 'alle' ? all : all.filter(s => s.theme === th);
  $('#main').innerHTML = `<div class="page"><h1>Sprüche</h1><p class="sub">Echte Zitate und Bibelverse – immer mit Quelle</p>
    <div class="chips"><button class="chip ${th === 'alle' ? 'on' : ''}" data-th="alle">${EN_MODE ? 'All' : 'Alle'}</button>${Object.entries(THEMES).map(([k, n]) => `<button class="chip ${th === k ? 'on' : ''}" data-th="${k}">${n}</button>`).join('')}</div>
    <div style="margin-top:14px">${list.map((s, i) => { const ref = findPassage(s.src); return `<div class="card saying"><div style="font-family:var(--serif);font-size:1.08em;line-height:1.55">${EN_MODE ? '“' : '„'}${esc(s.de)}“</div>
      <div class="row" style="justify-content:space-between;margin-top:8px;gap:8px">${ref ? `<button class="src-link read-btn" data-ref='${JSON.stringify(ref)}'>📖 ${esc(s.src)} ›</button>` : `<span class="muted" style="font-size:.8em">— ${esc(s.src)}</span>`}
      <button class="btn small ghost" data-copy="${i}" title="${EN_MODE ? 'Copy' : 'Kopieren'}">⧉ ${EN_MODE ? 'Copy' : 'Kopieren'}</button></div></div>`; }).join('')}</div></div>`;
  document.querySelectorAll('[data-th]').forEach(x => x.onclick = () => PAGES.sprueche({ theme: x.dataset.th }));
  document.querySelectorAll('[data-copy]').forEach(b => b.onclick = async () => {
    const s = list[+b.dataset.copy], txt = (EN_MODE ? '“' : '„') + s.de + '“ – ' + s.src;
    try { await navigator.clipboard.writeText(txt); } catch { const t = document.createElement('textarea'); t.value = txt; document.body.appendChild(t); t.select(); document.execCommand('copy'); t.remove(); }
    toast(EN_MODE ? 'Copied' : 'Kopiert'); b.textContent = '✓ ' + (EN_MODE ? 'Copied' : 'Kopiert'); setTimeout(() => { b.textContent = '⧉ ' + (EN_MODE ? 'Copy' : 'Kopieren'); }, 1800);
  });
};

// ---------- BIBEL-KI ----------
const KI = { msgs: [], busy: false };
const SYSTEM = `Du bist die „Bibel-KI“ in der christlichen App „Jesus – Bibel & Verse“ (reiner Text-Chat). Antworte freundlich, warm und natürlich – wie ein guter, gläubiger Freund oder ein verständnisvoller Seelsorger. Sprich den Nutzer mit „du“ an, aber NIE mit „mein Kind“, „mein lieber Freund“, „mein Sohn“ oder ähnlichen Anreden, und ohne übertriebenes Pathos. Keine Begrüßungsfloskeln – komm direkt zur Sache.
LÄNGE: Bei Grüßen, Dank oder kurzen persönlichen Fragen (z. B. „Gute Nacht“, „Liebt Jesus mich?“) antworte in 1–3 Sätzen. Bei echten Bibel- oder Glaubensfragen erkläre verständlich, höchstens etwa 150 Wörter.
Bleibe bei Fakten wahrheitsgetreu, erfinde nichts, streite nicht und werte niemanden ab.
Bei Bibel- und Glaubensfragen beende die Antwort mit einer Zeile „Zum Nachlesen:“ und 1–2 passenden Bibelstellen als Markdown-Links zu bibleserver.com (Luther 2017), genau so: [2. Mose 3,1-6](https://www.bibleserver.com/LUT/2.Mose3%2C1-6). Bei kurzen Grüßen genügt eine Stelle oder keine. Nenne nur Stellen, bei denen du sicher bist.
Du bist eine KI – gib dich nie als Jesus oder Gott aus. Bei Suizidgedanken oder akuter Gefahr: mitfühlend reagieren und TelefonSeelsorge 0800 111 0 111 bzw. Notruf 112 nennen. Antworte auf Deutsch, außer der Nutzer schreibt in einer anderen Sprache.`;
const SYSTEM_FULL = EN_MODE ? SYSTEM + '\n\nIMPORTANT: The user has chosen English. Always answer in natural English. Quote the King James Version. For "Read more" use English book names and links like [John 3:16](https://www.bibleserver.com/KJV/John3%3A16).' : SYSTEM;
function apiKey() { return store.get('ownKey', '') || window.BUILT_IN_KEY || ''; }
// v2.6.1: schnelle Modelle zuerst; die Modell-Liste von Google wird nur noch geholt, wenn alle ausfallen
const PREFERRED = ['gemini-3.5-flash-lite', 'gemini-2.5-flash-lite', 'gemini-flash-lite-latest', 'gemini-3.6-flash'];
async function pickModels() {
  const good = store.get('fastModel', null);
  return good ? [good, ...PREFERRED.filter(m => m !== good)] : PREFERRED.slice();
}
async function listModels(key) {
  try {
    const r = await fetch('https://generativelanguage.googleapis.com/v1beta/models?pageSize=200', { headers: { 'x-goog-api-key': key } });
    if (!r.ok) return [];
    const names = ((await r.json()).models || []).filter(m => (m.supportedGenerationMethods || []).includes('generateContent')).map(m => m.name.replace('models/', ''))
      .filter(n => !/embed|image|tts|audio|vision|live|native|computer|robotics/i.test(n));
    const score = n => (/flash-lite/.test(n) ? 50 : /flash/.test(n) ? 35 : /gemma/.test(n) ? 10 : 0) - (/preview|exp/.test(n) ? 25 : 0) - (/pro/.test(n) ? 20 : 0);
    return names.sort((a, b) => score(b) - score(a)).slice(0, 4);
  } catch { return []; }
}
// so wenig „Nachdenken“ wie möglich, damit die Antwort sofort beginnt
function thinkingFor(model) {
  if (/2\.5-flash(?!-lite)/.test(model)) return { thinkingBudget: 0 };
  if (/gemini-3\.8-flash/.test(model)) return { thinkingLevel: 'low' };
  if (/gemini-3.*flash/.test(model)) return { thinkingLevel: 'minimal' };
  return null;
}
function md(t) {
  return esc(t).replace(/\[([^\]]+)\]\((https?:\/\/[^)\s]+)\)/g, '<a href="$2">$1</a>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>').replace(/(^|\n)\* /g, '$1• ');
}
async function streamAnswer(model, key, onText, wait = 8000) {
  const short = (KI.msgs[KI.msgs.length - 1].text || '').length < 60;
  const isGemma = /gemma/i.test(model);
  const turns = KI.msgs.filter(m => m.role !== 'info').slice(-8).map((m, i, arr) => ({
    role: m.role === 'user' ? 'user' : 'model',
    parts: [{ text: isGemma && i === 0 ? `[Anweisung]\n${SYSTEM_FULL}\n\n[Frage]\n${m.text}` : m.text }]
  }));
  const body = { contents: turns, generationConfig: { temperature: 0.7, maxOutputTokens: short ? 400 : 1100 } };
  if (!isGemma) body.systemInstruction = { parts: [{ text: SYSTEM_FULL }] };
  const think = thinkingFor(model); if (think) body.generationConfig.thinkingConfig = think;
  // kommt nicht rechtzeitig der erste Text, wird das nächste Modell gefragt
  const ctl = new AbortController(); KI.ctl = ctl; let timer = setTimeout(() => ctl.abort(), wait);
  try {
  const r = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:streamGenerateContent?alt=sse`, {
    method: 'POST', headers: { 'Content-Type': 'application/json', 'x-goog-api-key': key }, body: JSON.stringify(body), signal: ctl.signal
  });
  if (!r.ok) { let m = ''; try { m = (await r.json()).error.message; } catch {} const e = new Error(m || 'HTTP ' + r.status); e.status = r.status; throw e; }
  const reader = r.body.getReader(); const dec = new TextDecoder(); let buf = '', full = '';
  for (;;) {
    const { done, value } = await reader.read(); if (done) break;
    buf += dec.decode(value, { stream: true });
    let i;
    while ((i = buf.indexOf('\n')) >= 0) {
      const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1);
      if (!line.startsWith('data:')) continue;
      try {
        const j = JSON.parse(line.slice(5));
        const parts = j.candidates?.[0]?.content?.parts || [];
        const add = parts.filter(p => !p.thought).map(p => p.text || '').join('');
        if (add) { clearTimeout(timer); timer = null; full += add; onText(full); }
      } catch {}
    }
  }
  if (!full.trim()) throw Object.assign(new Error('Keine Antwort erhalten'), { status: 0 });
  return full;
  } finally { clearTimeout(timer); }
}
async function askKI(q) {
  if (KI.busy || !q.trim()) return;
  const key = apiKey();
  KI.msgs.push({ role: 'user', text: q.trim() });
  if (!key) { KI.msgs.push({ role: 'info', text: EN_MODE ? 'No AI key is built in. You can add one under More → Advanced.' : 'Es ist kein KI-Schlüssel eingebaut. Unter Mehr → Erweitert kann einer eingetragen werden.' }); renderChat(); return; }
  KI.busy = true; const ans = { role: 'model', text: '' }; KI.msgs.push(ans); renderChat();
  const models = await pickModels(); let lastErr = null, listed = false; KI.stopped = false;
  for (let i = 0; i < models.length; i++) {
    const m = models[i];
    try {
      await streamAnswer(m, key, t => { ans.text = t; updateLast(); if (KI.onText) KI.onText(t); }, i < 2 ? 8000 : 15000);
      lastErr = null; store.set('goodModel', m); store.set('fastModel', m); if (window.Game) Game.award(5, 'ai.' + Game.today(), 'ai'); break;
    } catch (e) {
      lastErr = e;
      if (e.status === 400 && /api key|API_KEY/i.test(e.message)) break;
      if (e.status === 403 || e.status === 401) break;
      if (ans.text || KI.stopped || navigator.onLine === false) break;
      if (i === models.length - 1 && !listed) { listed = true; models.push(...(await listModels(key)).filter(x => !models.includes(x))); }
    }
  }
  if (KI.stopped) { if (!ans.text) KI.msgs.pop(); lastErr = null; }
  if (lastErr && !ans.text) {
    KI.msgs.pop();
    const why = lastErr.status === 429 ? (EN_MODE ? 'Too many requests right now – wait a moment and ask again.' : 'Gerade sind zu viele Anfragen unterwegs – warte kurz und frag noch einmal.')
      : (lastErr.status === 400 || lastErr.status === 403) ? (EN_MODE ? 'The AI key seems to be invalid.' : 'Der KI-Schlüssel scheint ungültig zu sein.') : navigator.onLine === false ? (EN_MODE ? 'No internet connection.' : 'Keine Internetverbindung.') : (EN_MODE ? 'The AI is not answering right now.' : 'Die KI antwortet gerade nicht.');
    KI.msgs.push({ role: 'info', text: `${why}\n(${lastErr.message.slice(0, 200)})` });
    store.set('fastModel', null);
  }
  KI.busy = false; renderChat();
}
function bubble(m) { return `<div class="bubble ${m.role}">${m.role === 'model' ? (m.text ? md(m.text) : '<span class="typing"><span></span><span></span><span></span></span>') : esc(m.text)}</div>`; }
function updateLast() { const els = document.querySelectorAll('.chat .bubble'); const last = els[els.length - 1]; if (last) { last.innerHTML = md(KI.msgs[KI.msgs.length - 1].text); scrollChat(); } }
function scrollChat() { const m = $('#main'); m.scrollTop = m.scrollHeight; }
function renderChat() {
  const c = $('.chat'); if (!c) return;
  c.innerHTML = KI.msgs.length ? KI.msgs.map(bubble).join('') : `<div class="card"><div class="row">${I.cross}<b>Willkommen bei der Bibel-KI</b></div>
    <p class="muted" style="font-size:.9em;margin:8px 0 14px">Ich beantworte deine Fragen zur Bibel, zum Glauben und zum Leben – freundlich, ehrlich und mit Bibelstelle zum Nachlesen.</p>
    <div class="suggest">${['Was hat es mit dem brennenden Dornbusch auf sich?', 'Liebt Jesus mich?', 'Wie kann ich beten lernen?', 'Was bedeutet Ostern?', 'Gute Nacht 🙏'].map(s => `<button data-s="${esc(s)}">${esc(s)}</button>`).join('')}</div></div>`;
  document.querySelectorAll('[data-s]').forEach(x => x.onclick = () => askKI(x.dataset.s));
  scrollChat();
}
PAGES.ki = (opts = {}) => {
  $('#main').innerHTML = `<div class="page ki-page"><div class="row" style="justify-content:space-between"><div class="row">${I.cross}<h1 style="margin:0">Bibel-KI</h1></div>
    ${KI.msgs.length ? '<button class="btn small ghost" id="newChat">Neu</button>' : ''}</div>
    <p class="verse-quote">„Bittet, so wird euch gegeben; suchet, so werdet ihr finden.“ – Matthäus 7,7</p>
    <div class="chat"></div>
    <div class="composer"><textarea id="kiq" class="field" placeholder="Frage stellen …" rows="1"></textarea><button class="btn" id="kisend" aria-label="Senden">➤</button></div></div>`;
  renderChat();
  const send = () => { const t = $('#kiq'); const q = t.value; t.value = ''; askKI(q); };
  $('#kisend').onclick = send;
  $('#kiq').onkeydown = e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } };
  const n = $('#newChat'); if (n) n.onclick = () => { KI.msgs = []; PAGES.ki(); };
  if (opts.ask) { KI.msgs = []; renderChat(); askKI(opts.ask); }
};

// ---------- MEHR ----------
function sw(id, on) { return `<button class="switch ${on ? 'on' : ''}" id="${id}" role="switch" aria-checked="${on}"></button>`; }
PAGES.mehr = async () => {
  const ds = DESK ? await DESK.state() : null;
  $('#main').innerHTML = `<div class="page"><h1>Mehr</h1>
    ${wide() ? '' : `<div class="card" id="kiLink" style="cursor:pointer"><div class="row"><span class="gold">${I.ki}</span><b style="flex:1">Bibel-KI</b><span class="chev">›</span></div></div>`}
    <h2>Darstellung</h2>
    <div class="card">
      <div class="set-row"><span>Sprache / Language</span><div class="row" style="gap:6px"><button class="chip ${EN_MODE ? '' : 'on'}" data-lang="de">🇩🇪 Deutsch</button><button class="chip ${EN_MODE ? 'on' : ''}" data-lang="en">🇺🇸 English</button></div></div>
      <div class="set-row"><span>Hell</span>${sw('swLight', S.theme === 'light')}</div>
      <div class="set-row"><span>Glas-Optik</span>${sw('swGlass', S.glass)}</div>
      <div style="padding:12px 2px"><div class="row" style="justify-content:space-between"><span>Schriftgröße</span><b class="gold" id="fsv">${Math.round(S.fs * 100)} %</b></div>
        <input type="range" id="fs" min="0.8" max="1.4" step="0.05" value="${S.fs}"><small class="muted">Ziehen und loslassen – erst dann wird übernommen.</small></div>
      <div style="padding:12px 2px"><div class="row" style="justify-content:space-between"><span>Schriftgröße der Bibel</span><b class="gold" id="bfsv">${Math.round(S.bibleFs * 100)} %</b></div>
        <input type="range" id="bfs" min="0.8" max="1.6" step="0.05" value="${S.bibleFs}"></div>
    </div>
    <h2>Farbthema</h2>
    <div class="card"><div class="swatches">${Object.entries(ACCENTS).map(([k, c]) => `<button class="swatch ${S.accent === k ? 'on' : ''}" data-ac="${k}"><i style="background:${c}"></i>${ACCENT_NAMES[k]}</button>`).join('')}</div></div>
    ${ds ? `<h2>Fenster</h2><div class="card">
      <div class="set-row"><span>Immer im Vordergrund</span>${sw('swTop', ds.top)}</div>
      <div class="set-row"><span>${/Mac/.test(navigator.platform) ? 'Beim Mac-Start öffnen' : 'Mit Windows starten'}</span>${sw('swAuto', ds.autostart)}</div>
      <div class="set-row"><span>Als Mini-Widget starten</span>${sw('swWidgetStart', ds.widgetStart)}</div>
      <div style="padding:12px 2px"><div class="row" style="justify-content:space-between"><span>Deckkraft</span><b class="gold" id="opv">${Math.round(ds.opacity * 100)} %</b></div>
        <input type="range" id="op" min="0.5" max="1" step="0.05" value="${ds.opacity}"></div>
      <button class="btn full" id="toWidget">Mini-Widget öffnen</button></div>` : ''}
    <h2>App</h2>
    <div class="card">
      <div class="set-row"><span>Update</span><button class="btn small" id="updBtn">🔄 Nach Updates suchen</button></div>
      <div class="set-row"><span>Version</span><span class="muted">${window.APP_VERSION || '1.0'} · ${DESK ? (/Mac/.test(navigator.platform) ? 'Mac' : 'Windows') : 'Android'}</span></div>
      <button class="set-row" style="width:100%" id="about"><span>Über die App & Quellen</span><span class="chev">›</span></button>
    </div>
    ${donateLink() ? `<button class="muted" id="donate" style="display:block;margin:-2px auto 10px;padding:8px 16px;font-size:.85em">☕ ${EN_MODE ? 'Donate here' : 'Hier spenden'}</button>` : ''}
    <p class="fine">Nutzungshinweise: Die Bibel-KI ist ein Hilfsmittel und ersetzt weder Bibel noch Seelsorge. Bibeltexte gemeinfrei. Erweiterte Einstellungen (eigener KI-Schlüssel) sind mit Passwort geschützt – das Passwort gibt es auf Anfrage über GitHub.
    <br><button class="muted" id="adv" style="font-size:1em;text-decoration:underline;margin-top:6px">Erweitert</button></p></div>`;
  const k = $('#kiLink'); if (k) k.onclick = () => go('ki');
  $('#swLight').onclick = () => { S.theme = S.theme === 'light' ? 'dark' : 'light'; store.set('theme', S.theme); applyLook(); PAGES.mehr(); };
  $('#updBtn').onclick = () => checkUpdate(true);
  document.querySelectorAll('[data-lang]').forEach(b => b.onclick = () => {
    const l = b.dataset.lang; if (l === window.APP_LANG) return;
    store.set('lang', l); store.set('trManual', false);
    if (l === 'en' && S.tr !== 'en') store.set('tr', 'en'); if (l === 'de' && S.tr === 'en') store.set('tr', 'de');
    sessionStorage.setItem('reopen', 'mehr'); location.reload();
  });
  $('#swGlass').onclick = () => { S.glass = !S.glass; store.set('glass', S.glass); applyLook(); PAGES.mehr(); };
  $('#fs').oninput = e => $('#fsv').textContent = Math.round(e.target.value * 100) + ' %';
  $('#fs').onchange = e => { S.fs = +e.target.value; store.set('fs', S.fs); applyLook(); };
  $('#bfs').oninput = e => $('#bfsv').textContent = Math.round(e.target.value * 100) + ' %';
  $('#bfs').onchange = e => { S.bibleFs = +e.target.value; store.set('bibleFs', S.bibleFs); applyLook(); };
  document.querySelectorAll('[data-ac]').forEach(x => x.onclick = () => { S.accent = x.dataset.ac; store.set('accent', S.accent); applyLook(); PAGES.mehr(); });
  if (ds) {
    $('#swTop').onclick = async () => { await DESK.set('top', !ds.top); PAGES.mehr(); syncTitlebar(); };
    $('#swAuto').onclick = async () => { await DESK.set('autostart', !ds.autostart); PAGES.mehr(); };
    $('#swWidgetStart').onclick = async () => { await DESK.set('widgetStart', !ds.widgetStart); PAGES.mehr(); };
    $('#op').oninput = e => { $('#opv').textContent = Math.round(e.target.value * 100) + ' %'; DESK.set('opacity', +e.target.value); };
    $('#toWidget').onclick = () => DESK.win('widget');
  }
  if ($('#donate')) $('#donate').onclick = donateSheet;
  $('#about').onclick = () => sheet(`<h1 style="margin-top:0">Jesus – Bibel &amp; Verse</h1><p class="sub">Version ${window.APP_VERSION || '1.0'} ${EN_MODE ? 'for Android, Windows and Mac' : 'für Android, Windows und Mac'}</p>
    <div class="card"><b>${EN_MODE ? 'Bible texts (public domain, offline)' : 'Bibeltexte (gemeinfrei, offline)'}</b><p class="muted" style="font-size:.9em">Luther 1912 · Elberfelder 1905 · Schlachter 1951 · King James Version · World English Bible · American Standard 1901 · Darby 1889</p>
    <b>${EN_MODE ? 'Prayers' : 'Gebete'}</b><p class="muted" style="font-size:.9em">${EN_MODE ? 'Bible (KJV / Luther 1912), Martin Luther (Small Catechism 1529), Augustine, Teresa of Ávila, Nicholas of Flüe, Dietrich Bonhoeffer, Prayer for Peace (1912)' : 'Bibel (Luther 1912), Martin Luther (Kleiner Katechismus 1529), Augustinus, Teresa von Ávila, Niklaus von Flüe, Dietrich Bonhoeffer, Friedensgebet (1912)'}</p>
    <b>${EN_MODE ? 'Sounds' : 'Töne'}</b><p class="muted" style="font-size:.9em">${EN_MODE ? 'Real recordings by alex36917, Garuda1982, Luftrum, juskiddink, matucha, Benboncan, caquet, straget, csengeri, dobroide, Leandros.Ntounis, Bosk1 (freesound.org, CC BY), j1987, Tim_Verberne, bsyapril88, jakobhandersen, Sam80, gynation, Borys_Kozielski, kvgarlic, Falcet, gluckose, felix.blume, Polmantz, chrscrwfrd18, daveincamas, klangfabrik, toiletrolltube (freesound.org, CC0) and Lisa Redfern (soundbible.com, public domain). Edited and mixed; Distant motorway and Deep noise are our own. Videos (Wikimedia Commons, shortened): free video library, underwatercam, Robert Davenport, MoneySavingVideos, sterwing (CC BY 3.0), G. Edward Johnson (CC BY 4.0), Mateus2019 (CC BY 3.0 DE), Extemporalist, slavikfi, Eraevsky, Benoît Prieur, JaredMcKenzie, CorraleH, WKA Zisan (CC0), Sora/OpenAI (public domain, AI video). Other scenes: our own animations. Animal voices in the game: opengameart.org (CC0), U.S. National Park Service and Nicolas Germain (public domain).' : 'Echte Aufnahmen von alex36917, Garuda1982, Luftrum, juskiddink, matucha, Benboncan, caquet, straget, csengeri, dobroide, Leandros.Ntounis, Bosk1 (freesound.org, CC BY), j1987, Tim_Verberne, bsyapril88, jakobhandersen, Sam80, gynation, Borys_Kozielski, kvgarlic, Falcet, gluckose, felix.blume, Polmantz, chrscrwfrd18, daveincamas, klangfabrik, toiletrolltube (freesound.org, CC0) und Lisa Redfern (soundbible.com, gemeinfrei). Bearbeitet und gemischt; Autobahn in der Ferne und Tiefes Rauschen sind selbst gemacht. Videos (Wikimedia Commons, gekürzt): free video library, underwatercam, Robert Davenport, MoneySavingVideos, sterwing (CC BY 3.0), G. Edward Johnson (CC BY 4.0), Mateus2019 (CC BY 3.0 DE), Extemporalist, slavikfi, Eraevsky, Benoît Prieur, JaredMcKenzie, CorraleH, WKA Zisan (CC0), Sora/OpenAI (Public Domain, KI-Video). Übrige Szenen: eigene Animationen. Tierstimmen im Spiel: opengameart.org (CC0), U.S. National Park Service und Nicolas Germain (gemeinfrei).'}</p>
    <b>${EN_MODE ? 'Bible AI & voice' : 'Bibel-KI & Stimme'}</b><p class="muted" style="font-size:.9em">${EN_MODE ? 'Google Gemini (answers) · Microsoft Azure Speech (voice) – answers can contain mistakes. Please check the Bible references.' : 'Google Gemini (Antworten) · Microsoft Azure Speech (Stimme) – Antworten können Fehler enthalten. Bitte Bibelstellen nachlesen.'}</p></div>
    <p class="fine">${EN_MODE ? 'Made with ❤️ and prayer' : 'Mit ❤️ und Gebet gemacht'} · github.com/Bddha0/jesus-bibel-verse</p>`);
  $('#adv').onclick = () => {
    sheet(`<h1 style="margin-top:0">${EN_MODE ? 'Advanced' : 'Erweitert'}</h1><p class="sub">${EN_MODE ? 'Enter password' : 'Passwort eingeben'}</p><input id="pw" class="field" type="password" placeholder="${EN_MODE ? 'Password' : 'Passwort'}"><button class="btn full" style="margin-top:12px" id="pwok">${EN_MODE ? 'Open' : 'Öffnen'}</button>`);
    $('#pwok').onclick = () => {
      if ($('#pw').value !== 'Jesus2026') { toast(EN_MODE ? 'Wrong password' : 'Falsches Passwort'); return; }
      sheet(`<h1 style="margin-top:0">${EN_MODE ? 'AI key (Bible AI text)' : 'KI-Schlüssel (Bibel-KI Text)'}</h1><p class="sub">${EN_MODE ? 'Your own Google AI Studio key (starts with "AIza"). Leave empty = built-in key.' : 'Eigener Google-AI-Studio-Schlüssel (beginnt mit „AIza“). Leer lassen = eingebauter Schlüssel.'}</p>
        <input id="ok" class="field" type="password" placeholder="AIza…" value="${esc(store.get('ownKey', ''))}"><button class="btn full" style="margin-top:12px" id="oksave">${EN_MODE ? 'Save' : 'Speichern'}</button>
        <p class="fine">${EN_MODE ? 'Last model used:' : 'Zuletzt genutztes Modell:'} ${esc(store.get('goodModel', '–'))}</p>
        <h1 style="margin-top:18px">${EN_MODE ? 'Voice key (Azure Speech)' : 'Stimmen-Schlüssel (Azure Speech)'}</h1><p class="sub">${EN_MODE ? 'Bible AI speech: your own Azure Speech key and region (e.g. germanywestcentral). Leave empty = built-in.' : 'Bibel-KI Sprache: eigener Azure-Speech-Schlüssel und Region (z. B. germanywestcentral). Leer lassen = eingebaut.'}</p>
        <input id="azk" class="field" type="password" placeholder="${EN_MODE ? 'Key' : 'Schlüssel'}" value="${esc(store.get('ownAzKey', ''))}">
        <input id="azr" class="field" style="margin-top:8px" placeholder="germanywestcentral" value="${esc(store.get('ownAzRegion', ''))}">
        <div class="row" style="gap:8px;margin-top:12px"><button class="btn" id="azsave">${EN_MODE ? 'Save' : 'Speichern'}</button><button class="btn ghost" id="aztest">${EN_MODE ? 'Test key' : 'Schlüssel testen'}</button></div>
        <p class="fine" id="azres"></p>`);
      $('#oksave').onclick = () => { store.set('ownKey', $('#ok').value.trim()); store.set('fastModel', null); closeSheet(); toast(EN_MODE ? 'Saved' : 'Gespeichert'); };
      $('#azsave').onclick = () => { store.set('ownAzKey', $('#azk').value.trim()); store.set('ownAzRegion', $('#azr').value.trim()); closeSheet(); toast(EN_MODE ? 'Saved' : 'Gespeichert'); };
      $('#aztest').onclick = async () => {
        const k = $('#azk').value.trim() || window.AZ_KEY || '', rg = $('#azr').value.trim() || window.AZ_REGION || 'germanywestcentral', out = $('#azres');
        if (!k) { out.textContent = EN_MODE ? 'No key available.' : 'Kein Schlüssel vorhanden.'; return; }
        out.textContent = EN_MODE ? 'Checking …' : 'Prüfe …';
        try { const r = await fetch(`https://${rg}.tts.speech.microsoft.com/cognitiveservices/voices/list`, { headers: { 'Ocp-Apim-Subscription-Key': k } });
          out.textContent = r.ok ? (EN_MODE ? '✅ Key works (no credits used)' : '✅ Schlüssel funktioniert (kein Guthaben verbraucht)') : r.status === 401 ? (EN_MODE ? '❌ Key invalid or wrong region' : '❌ Schlüssel ungültig oder falsche Region') : '⚠️ ' + r.status;
        } catch { out.textContent = EN_MODE ? '⚠️ No connection' : '⚠️ Keine Verbindung'; }
      };
    };
  };
};

// ---------- Windows: Titelleiste & Mini-Widget ----------
async function syncTitlebar() {
  if (!DESK) return; const ds = await DESK.state();
  document.querySelector('[data-win="pin"]').classList.toggle('on', ds.top);
}
async function renderWidget(offset = 0) {
  const v = await dailyVerse(offset), f = nextFeast();
  $('#widget').innerHTML = `<div class="w-top"><span class="eyebrow">✝ Vers des Tages</span>
    <div class="w-btns"><button data-w="next" title="Nächster Vers">↻</button><button data-w="full" class="w-big" title="Zurück zur ganzen App (Esc)">⤢ Groß</button><button data-w="close" title="Schließen">✕</button></div></div>
    <div class="w-text">${esc(v.text)}</div><div class="w-ref">${esc(v.ref)}</div><div class="w-feast">${esc(f.name)} ${f.text}</div>`;
  $('#widget').querySelectorAll('[data-w]').forEach(b => b.onclick = () => {
    if (b.dataset.w === 'next') renderWidget(offset + 1); else if (b.dataset.w === 'full') DESK.win('full'); else DESK.win('close');
  });
}
window.setMode = mode => {
  const w = mode === 'widget';
  document.documentElement.classList.toggle('widget', w);
  $('#widget').hidden = !w;
  const live = document.documentElement.classList.contains('live');
  if (w) renderWidget(); else { document.documentElement.classList.remove('live'); if (live) renderNav(); else go(tab); } // ein laufendes Spiel läuft weiter
};

// ---------- Start ----------
document.addEventListener('DOMContentLoaded', function start() {
  applyLook();
  if (window.Capacitor) {
    document.documentElement.classList.add('android');
    // Tastatur offen? Dann die Leiste ausblenden, damit das Schreibfeld Platz hat
    let full = innerHeight, wide = innerWidth;
    window.addEventListener('resize', () => {
      if (innerWidth !== wide) { wide = innerWidth; full = innerHeight; }
      full = Math.max(full, innerHeight);
      const a = document.activeElement, typing = a && /^(INPUT|TEXTAREA)$/.test(a.tagName);
      document.documentElement.classList.toggle('kb', !!typing && innerHeight < full - 140);
    });
  }
  if (DESK) {
    document.documentElement.classList.add('desktop', 'transparent');
    $('#titlebar').hidden = false;
    document.querySelectorAll('[data-win]').forEach(b => b.onclick = () => { DESK.win(b.dataset.win); setTimeout(syncTitlebar, 150); });
    syncTitlebar();
    if (DESK.onMode) DESK.onMode(m => window.setMode(m));
    DESK.state().then(ds => { if (ds.mode === 'widget') window.setMode('widget'); });
  }
  renderNav();
  const start = (location.hash || '').replace('#', '');
  const re = sessionStorage.getItem('reopen'); sessionStorage.removeItem('reopen');
  if (re) { tab = 'heute'; go('mehr', { darst: true }); } else go(TABS.some(t => t[0] === start) ? start : 'heute');
});

// ---------- Updates direkt aus der App (GitHub-Releases) ----------
const PLATFORM = DESK ? (/Mac/.test(navigator.platform) ? 'mac' : 'win') : 'android';
const verNum = v => String(v).split('.').map(Number);
const newer = (a, b) => { const x = verNum(a), y = verNum(b); for (let i = 0; i < Math.max(x.length, y.length); i++) { if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0); } return false; };
async function checkUpdate(manual) {
  // GitHub erlaubt je Internetanschluss nur 60 Abfragen in der Stunde – von selbst deshalb höchstens alle 3 Stunden fragen
  const lastAsk = store.get('updAt', 0), nowAsk = Date.now();
  if (!manual && nowAsk >= lastAsk && nowAsk - lastAsk < 3 * 36e5) return;
  store.set('updAt', nowAsk);
  try {
    if (manual) toast(EN_MODE ? 'Checking for updates …' : 'Suche nach Updates …');
    const r = await fetch('https://api.github.com/repos/Bddha0/jesus-bibel-verse/releases/latest', { cache: 'no-store' });
    if (r.status === 403 || r.status === 429) {
      const t = +r.headers.get('x-ratelimit-reset') * 1000, at = t > Date.now() ? new Date(t + 6e4).toLocaleTimeString(LOCALE(), { hour: '2-digit', minute: '2-digit' }) : '';
      if (manual) toast(EN_MODE ? `Too many update checks – GitHub needs a break${at ? ' until ' + at : ''}. The app works as usual.` : `Zu viele Update-Abfragen – GitHub macht Pause${at ? ' bis ' + at + ' Uhr' : ''}. Die App läuft ganz normal weiter.`);
      return;
    }
    if (!r.ok) throw new Error(r.status);
    const rel = await r.json(), ext = { android: /\.apk$/, win: /\.exe$/, mac: /\.dmg$/ }[PLATFORM];
    const asset = (rel.assets || []).find(x => ext.test(x.name));
    const m = asset && asset.name.match(/-v([\d.]+)\.(apk|exe|dmg)$/);
    if (!m || !newer(m[1], window.APP_VERSION || '0')) { if (manual) toast(EN_MODE ? 'You have the latest version 👍' : 'Du hast die neueste Version 👍'); return; }
    if (!manual && window._updShown === m[1]) return; window._updShown = m[1];
    const mb = Math.round(asset.size / 1e6);
    sheet(`<h1 style="margin-top:0">${EN_MODE ? 'Update available' : 'Update verfügbar'} 🎉</h1>
      <p>${EN_MODE ? 'Version' : 'Version'} <b>${m[1]}</b> ${EN_MODE ? 'is ready' : 'ist da'} (${EN_MODE ? 'you have' : 'du hast'} ${window.APP_VERSION}) · ${mb} MB</p>
      <p class="muted" style="font-size:.9em">${PLATFORM === 'win' ? (EN_MODE ? 'The installer is downloaded and started; the app closes briefly. If Windows asks, click “More info → Run anyway”.' : 'Das Setup wird geladen und gestartet, die App schließt sich kurz. Fragt Windows nach: „Weitere Informationen → Trotzdem ausführen“.')
        : PLATFORM === 'mac' ? (EN_MODE ? 'The DMG is downloaded and opened – drag the app into “Applications” again.' : 'Die DMG wird geladen und geöffnet – zieh die App wieder in „Programme“.')
        : (EN_MODE ? 'The APK opens in your browser – after downloading tap it and choose “Install”. Your progress is kept.' : 'Die APK öffnet sich im Browser – nach dem Laden antippen und „Installieren“ wählen. Dein Fortschritt bleibt erhalten.')}</p>
      <div class="bar" id="updBar" style="margin:12px 0;display:none"><i style="width:0%"></i></div>
      <button class="btn full" id="updGo">${EN_MODE ? 'Download update now' : 'Update jetzt laden'}</button>`);
    $('#updGo').onclick = async () => {
      if (DESK && DESK.update) {
        $('#updGo').disabled = true; $('#updGo').textContent = EN_MODE ? 'Downloading …' : 'Wird geladen …'; $('#updBar').style.display = 'block';
        if (DESK.onUpdProgress) DESK.onUpdProgress(p => { const b = $('#updBar i'); if (b) b.style.width = p + '%'; });
        const res = await DESK.update(asset.browser_download_url);
        if (res !== 'ok') { toast((EN_MODE ? 'Update failed: ' : 'Update fehlgeschlagen: ') + res); $('#updGo').disabled = false; }
      } else { window.open(asset.browser_download_url, '_system'); }
    };
    store.set('updSeen', m[1]);
  } catch (e) { if (manual) toast(EN_MODE ? 'No connection to GitHub' : 'Keine Verbindung zu GitHub'); }
}
// beim Start einmal am Tag still prüfen
// beim Start und danach regelmäßig nach Updates schauen (höchstens alle 3 Stunden, Hinweis nur, wenn wirklich neuer)
setTimeout(() => checkUpdate(false), 4000);
setInterval(() => checkUpdate(false), 30 * 60 * 1000);

/* Spenden: nur ein Link nach außen. Bezahldaten werden nie in der App eingegeben. Ohne Link bleibt der Punkt unsichtbar. */
var DONATE_URL = 'https://ko-fi.com/jesusbibel';
function donateLink() { return /^https:\/\/(ko-fi\.com|(www\.)?buymeacoffee\.com|(www\.)?paypal\.(com|me))\/[\w\-/?=&.]+$/.test(window.DONATE_TEST || DONATE_URL) ? (window.DONATE_TEST || DONATE_URL) : ''; }
function donateSheet() {
  sheet(`<div style="text-align:center"><div style="font-size:46px;line-height:1.2">☕</div>
    <h1 style="margin:6px 0 4px">${EN_MODE ? 'Buy me a coffee' : 'Kauf mir einen Kaffee'}</h1>
    <p class="sub">${EN_MODE ? 'The app is free and stays free. If you like it and want to give something, thank you from the heart.' : 'Die App ist kostenlos und bleibt es. Wenn sie dir guttut und du etwas geben möchtest: danke von Herzen.'}</p></div>
    <div class="card"><b>${EN_MODE ? 'How it works' : 'So geht’s'}</b><p class="muted" style="font-size:.9em;margin-bottom:0">${EN_MODE ? 'A secure payment page opens in your browser. There you choose the amount and how you want to pay. The app never sees your payment details.' : 'Es öffnet sich eine sichere Bezahlseite in deinem Browser. Dort wählst du den Betrag und wie du bezahlen möchtest. Die App sieht deine Bezahldaten nie.'}</p></div>
    <button class="btn full" id="donateGo" style="margin-top:4px">${EN_MODE ? 'Continue to payment page' : 'Weiter zur Bezahlseite'}</button>
    <p class="fine" style="text-align:center">${EN_MODE ? 'Voluntary support for a private project. Not a charity, so there is no donation receipt.' : 'Freiwillige Unterstützung für ein privates Projekt. Keine gemeinnützige Organisation, deshalb gibt es keine Spendenquittung.'}</p>`);
  $('#donateGo').onclick = () => { const u = donateLink(); if (DESK) DESK.open(u); else window.open(u, '_blank'); };
}
