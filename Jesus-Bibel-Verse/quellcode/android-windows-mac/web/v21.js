// ===================== Version 2.1 =====================
// Darstellung als eigene Seite · KI-Knopf mit Jesus-Kopf · ElevenLabs-Stimmen (Vorlesen + Sprechen)
// Mikrofon-Auswahl am PC/Mac · Propheten-Quiz (100 Fragen) · Update-Hinweis
const L = (de, en) => (EN_MODE ? en : de);

// ---------- Einstellungen ----------
const VOICES = {
  de: [['S3B28HJQD38WYxWyv9pR', L('Saurom – tief & kinoreif', 'Saurom – deep & cinematic')], ['5KvpaGteYkNayiswuX2h', L('Helmut – tief & erfahren', 'Helmut – deep & seasoned')], ['nPczCjzI2devNBz1zQrb', L('Brian – ruhig & tröstend (gratis)', 'Brian – calm & comforting (free)')], ['JBFqnCBsd6RMkjVDRZzb', L('George – warmer Erzähler (gratis)', 'George – warm storyteller (free)')], ['pqHfZKP75CvOlQylNhV4', L('Bill – weise & reif (gratis)', 'Bill – wise & mature (free)')], ['onwK4e9ZLuTAKqWW03F9', L('Daniel – ruhiger Sprecher (gratis)', 'Daniel – steady speaker (free)')], ['cjVigY5qzO86Huf0OWal', L('Eric – vertrauensvoll (gratis)', 'Eric – trustworthy (free)')], ['pNInz6obpgDQGcFmaJgB', L('Adam – kraftvoll (gratis)', 'Adam – strong (free)')]],
  en: [['AyUH0Pu6NRwQV6bOdfNx', 'Connery – deep storyteller'], ['UII4xWDUviYCKDpBl5jC', 'Ryan – Voice of God'],
       ['lq54vpRoRcv3t1yuipSo', 'Mattstead – warm & encouraging'], ['d3qrd1ge6zWDvUxIeXiH', 'Final Boss – very dark'], ['nPczCjzI2devNBz1zQrb', 'Brian – deep & comforting (free)'], ['JBFqnCBsd6RMkjVDRZzb', 'George – warm storyteller (free)'], ['pqHfZKP75CvOlQylNhV4', 'Bill – wise & mature (free)'], ['onwK4e9ZLuTAKqWW03F9', 'Daniel – steady broadcaster (free)'], ['cjVigY5qzO86Huf0OWal', 'Eric – trustworthy (free)'], ['pNInz6obpgDQGcFmaJgB', 'Adam – firm (free)']]
};
S.kiIcon = store.get('kiIcon', true);
S.autoRead = store.get('autoRead', false);
S.fabSize = store.get('fabSize', 1);
S.vol = store.get('vol', 1); S.rate = store.get('rate', 1); S.imgSize = store.get('imgSize', 1);
function applyImgSize() { document.documentElement.style.setProperty('--imgz', S.imgSize); }
applyImgSize();
function applyFabSize() { const f = document.getElementById('kiFab'); if (!f) return; const px = Math.round(64 * S.fabSize); f.style.width = f.style.height = px + 'px'; f.dataset.half = px / 2; const p = store.get('fabPos', { x: 0.92, y: 0.8 }); f.style.left = `calc(${p.x * 100}% - ${px / 2}px)`; f.style.top = `calc(${p.y * 100}% - ${px / 2}px)`; }
S.voiceDe = store.get('voiceDe', VOICES.de[0][0]);
S.voiceEn = store.get('voiceEn', VOICES.en[0][0]);
const elKey = () => ''; // v2.6: ElevenLabs entfernt – Stimme nur noch über Azure Speech (sonst Gerätestimme)
// Azure Speech (kostenloser Tarif F0): erste Wahl für Vorlesen und Spracherkennung, ElevenLabs als Ersatz
const azKey = () => (store.get('ownAzKey', '') || window.AZ_KEY || '').trim();
const azRegion = () => (store.get('ownAzRegion', '') || window.AZ_REGION || 'germanywestcentral').trim();
const voiceKey = () => azKey() || elKey();
const VOICES_AZ = {
  de: [['de-DE-ConradNeural', L('Conrad – ruhig & klar', 'Conrad – calm & clear')], ['de-DE-KillianNeural', L('Killian – warm', 'Killian – warm')],
       ['de-DE-FlorianMultilingualNeural', L('Florian – natürlich', 'Florian – natural')], ['de-DE-KatjaNeural', L('Katja – freundlich', 'Katja – friendly')], ['de-DE-AmalaNeural', L('Amala – sanft', 'Amala – gentle')]],
  en: [['en-US-AndrewNeural', 'Andrew – warm & confident'], ['en-US-BrianNeural', 'Brian – calm'], ['en-US-GuyNeural', 'Guy – clear'],
       ['en-US-ChristopherNeural', 'Christopher – deep'], ['en-US-DavisNeural', 'Davis – relaxed'], ['en-US-JennyNeural', 'Jenny – friendly']]
};
S.azDe = store.get('azDe', VOICES_AZ.de[0][0]); S.azEn = store.get('azEn', VOICES_AZ.en[0][0]);
const voiceEnglish = () => (S.voiceActive === 'auto' ? EN_MODE : S.voiceActive === 'en');
const xmlEsc = t => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
async function azTTS(text) {
  const v = voiceEnglish() ? S.azEn : S.azDe, rate = Math.round(((S.rate || 1) - 1) * 100);
  const ssml = `<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="${v.slice(0, 5)}"><voice name="${v}"><prosody rate="${rate >= 0 ? '+' : ''}${rate}%">${xmlEsc(text)}</prosody></voice></speak>`;
  const r = await fetch(`https://${azRegion()}.tts.speech.microsoft.com/cognitiveservices/v1`, {
    method: 'POST', headers: { 'Ocp-Apim-Subscription-Key': azKey(), 'Content-Type': 'application/ssml+xml', 'X-Microsoft-OutputFormat': 'audio-24khz-48kbitrate-mono-mp3' }, body: ssml });
  if (!r.ok) throw new Error('Azure ' + r.status);
  return URL.createObjectURL(await r.blob());
}
// Aufnahme → WAV 16 kHz mono (das versteht Azure)
async function toWav16k(blob) {
  const ac = new (window.AudioContext || window.webkitAudioContext)(); const buf = await ac.decodeAudioData(await blob.arrayBuffer()); ac.close();
  const off = new OfflineAudioContext(1, Math.max(1, Math.ceil(buf.duration * 16000)), 16000), src = off.createBufferSource();
  src.buffer = buf; src.connect(off.destination); src.start(); const d = (await off.startRendering()).getChannelData(0);
  const v = new DataView(new ArrayBuffer(44 + d.length * 2)), w = (o, t) => { for (let i = 0; i < t.length; i++) v.setUint8(o + i, t.charCodeAt(i)); };
  w(0, 'RIFF'); v.setUint32(4, 36 + d.length * 2, true); w(8, 'WAVE'); w(12, 'fmt '); v.setUint32(16, 16, true); v.setUint16(20, 1, true); v.setUint16(22, 1, true);
  v.setUint32(24, 16000, true); v.setUint32(28, 32000, true); v.setUint16(32, 2, true); v.setUint16(34, 16, true); w(36, 'data'); v.setUint32(40, d.length * 2, true);
  for (let i = 0; i < d.length; i++) { const x = Math.max(-1, Math.min(1, d[i])); v.setInt16(44 + i * 2, x < 0 ? x * 0x8000 : x * 0x7FFF, true); }
  return new Blob([v], { type: 'audio/wav' });
}
async function azSTT(blob) {
  const wav = await toWav16k(blob), lang = EN_MODE ? 'en-US' : 'de-DE';
  const r = await fetch(`https://${azRegion()}.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1?language=${lang}&format=simple`, {
    method: 'POST', headers: { 'Ocp-Apim-Subscription-Key': azKey(), 'Content-Type': 'audio/wav; codecs=audio/pcm; samplerate=16000', Accept: 'application/json' }, body: wav });
  if (!r.ok) throw new Error('Azure ' + r.status);
  return ((await r.json()).DisplayText || '').trim();
}
S.voiceActive = store.get('voiceActive', 'auto');
const curVoice = () => ((S.voiceActive === 'auto' ? EN_MODE : S.voiceActive === 'en') ? S.voiceEn : S.voiceDe);

// ---------- Die Bibel-KI steht ganz oben unter „Mehr“, nicht mehr in der Leiste ----------
function syncKiTab() {
  const i = TABS.findIndex(t => t[0] === 'ki'); if (i >= 0) TABS.splice(i, 1);
  renderNav();
}

// ---------- Vorlesen mit ElevenLabs ----------
const Speech = { audio: null, tok: 0 };
function speechText(t) {
  return String(t).replace(/\[([^\]]+)\]\([^)]+\)/g, '$1').replace(/https?:\/\/\S+/g, '').replace(/[*_#>`]/g, '')
    .replace(/\s+\n/g, '\n').replace(/\n{2,}/g, '\n').trim();
}
function chunks(t, max = 1600) {
  const out = []; let cur = '';
  for (const s of t.split(/(?<=[.!?;:])\s+/)) { if ((cur + ' ' + s).length > max && cur) { out.push(cur); cur = s; } else cur = cur ? cur + ' ' + s : s; }
  if (cur) out.push(cur);
  // erstes Stück kurz halten, damit die Stimme schneller startet
  if (out.length && out[0].length > 220) { const m = out[0].match(/^.{40,220}?[.!?;:,](\s|$)/); if (m) out.splice(0, 1, m[0].trim(), out[0].slice(m[0].length).trim()); }
  return out.filter(Boolean);
}
const FREE_VOICE = 'nPczCjzI2devNBz1zQrb'; let fbWarned = false, useFree = false;
const FREE_IDS = new Set(VOICES.de.slice(2).map(v => v[0]));
async function ttsBlob(text) {
  if (azKey()) { try { return await azTTS(text); } catch (e) { if (!elKey()) throw e; } }
  if (useFree && !FREE_IDS.has(curVoice())) return ttsOnce(text, FREE_VOICE);
  try { return await ttsOnce(text, curVoice()); }
  catch (e) {
    if (FREE_IDS.has(curVoice())) throw e;
    useFree = true;
    const u = await ttsOnce(text, FREE_VOICE);
    if (!fbWarned) { fbWarned = true; toast(L('Gewählte Stimme nicht verfügbar (', 'Chosen voice unavailable (') + e.message + L(') – Brian liest vor.', ') – Brian is reading.')); }
    return u;
  }
}
async function ttsOnce(text, vid) {
  const r = await fetch(`https://api.elevenlabs.io/v1/text-to-speech/${vid}?output_format=mp3_44100_128`, {
    method: 'POST', headers: { 'xi-api-key': elKey(), 'Content-Type': 'application/json', Accept: 'audio/mpeg' },
    body: JSON.stringify({ text, model_id: 'eleven_flash_v2_5', ...(S.voiceActive === 'auto' ? { language_code: EN_MODE ? 'en' : 'de' } : {}), voice_settings: { stability: 0.55, similarity_boost: 0.8 } })
  });
  if (!r.ok) { let m = ''; try { m = (await r.json()).detail.message; } catch {} throw new Error(m || 'HTTP ' + r.status); }
  return URL.createObjectURL(await r.blob());
}
function stopSpeak() { Speech.tok++; for (const k of ['wake', 'stopped']) { const f = Speech[k]; Speech[k] = null; if (f) f(); } if (Speech.audio) { Speech.audio.pause(); Speech.audio = null; } if ('speechSynthesis' in window) speechSynthesis.cancel(); speakBar(false); }
// Nächstes sprechbares Stück ab `pos`: nur ganze Sätze, nie mitten in einem Link oder in „2. Mose“
function nextPart(raw, pos, done, min) {
  if (done) return raw.length > pos ? raw.length : 0;
  const re = /[.!?…](?=\s)|\n/g; re.lastIndex = pos; let m;
  while ((m = re.exec(raw))) {
    const end = m.index + 1, part = raw.slice(pos, end);
    if (m[0] === '.' && /\d/.test(raw[m.index - 1] || '')) continue;
    if (part.trim().length < min) continue;
    if ((part.match(/\[/g) || []).length !== (part.match(/\]/g) || []).length || /\]\([^)]*$/.test(part)) continue;
    return end;
  }
  return 0;
}
// Liest eine Antwort schon vor, während sie noch geschrieben wird
function speakLive(title, onStart) {
  stopSpeak();
  const tok = Speech.tok, q = []; let raw = '', pos = 0, done = false, n = 0;
  const alive = () => tok === Speech.tok, wake = () => { const w = Speech.wake; Speech.wake = null; if (w) w(); };
  const cut = () => { let e; while (alive() && (e = nextPart(raw, pos, done, n ? 120 : 20))) { const t = speechText(raw.slice(pos, e)); pos = e; if (t) { n++; const b = ttsBlob(t); b.catch(() => {}); q.push(b); } } wake(); };
  const finished = (async () => {
    try {
      for (let first = true; alive(); first = false) {
        while (alive() && !q.length) { if (done) return; await new Promise(r => { Speech.wake = r; }); }
        if (!alive()) return;
        const url = await q.shift(); if (!alive()) return;
        if (first) { speakBar(true, title); if (onStart) onStart(); }
        await new Promise(res => { const a = new Audio(url); a.volume = S.vol; Speech.audio = a; Speech.stopped = res; a.onended = res; a.onerror = res; a.play().catch(res); });
        URL.revokeObjectURL(url); if (alive()) Speech.audio = null;
      }
    } catch (e) { toast(L('Vorlesen fehlgeschlagen: ', 'Reading aloud failed: ') + e.message.slice(0, 120)); }
    finally { if (alive()) speakBar(false); }
  })();
  return { feed: t => { raw = t; cut(); }, end: t => { if (t) raw = t; done = true; cut(); return finished; }, alive };
}
async function speak(text, title) {
  stopSpeak();
  if (!voiceKey()) {
    // ohne Azure-Schlüssel: Stimme des Geräts
    if (!('speechSynthesis' in window)) { toast(L('Keine Stimme verfügbar.', 'No voice available.')); return; }
    const u = new SpeechSynthesisUtterance(speechText(text)); u.lang = EN_MODE ? 'en-US' : 'de-DE'; u.volume = S.vol; u.rate = S.rate || 1;
    speakBar(true, title); u.onend = u.onerror = () => speakBar(false); speechSynthesis.speak(u); return;
  }
  const tok = Speech.tok, parts = chunks(speechText(text));
  if (!parts.length) return;
  speakBar(true, title);
  try {
    let next = ttsBlob(parts[0]);
    for (let i = 0; i < parts.length; i++) {
      const url = await next; if (tok !== Speech.tok) return;
      if (i + 1 < parts.length) next = ttsBlob(parts[i + 1]);
      await new Promise(res => { const a = new Audio(url); a.volume = S.vol; a.playbackRate = azKey() ? 1 : S.rate; Speech.audio = a; a.onended = res; a.onerror = res; a.play().catch(res); });
      URL.revokeObjectURL(url); if (tok !== Speech.tok) return;
    }
  } catch (e) { toast(L('Vorlesen fehlgeschlagen: ', 'Reading aloud failed: ') + e.message.slice(0, 120)); }
  if (tok === Speech.tok) speakBar(false);
}
function speakBar(on, title) {
  let b = $('#speakBar');
  if (!on) { if (b) b.remove(); return; }
  if (!b) { b = document.createElement('div'); b.id = 'speakBar'; document.body.appendChild(b); }
  b.innerHTML = `<span class="sb-wave"><i></i><i></i><i></i></span><span class="grow">${esc(title || L('Wird vorgelesen …', 'Reading aloud …'))}</span><button id="sbStop">⏹ ${L('Stopp', 'Stop')}</button>`;
  $('#sbStop').onclick = stopSpeak;
}

// ---------- Sprechen: Mikrofon wählen, aufnehmen, in Text umwandeln ----------
async function micDevices() {
  try { const s = await navigator.mediaDevices.getUserMedia({ audio: true }); s.getTracks().forEach(t => t.stop()); } catch (e) { throw new Error(L('Kein Zugriff aufs Mikrofon', 'No microphone access')); }
  return (await navigator.mediaDevices.enumerateDevices()).filter(d => d.kind === 'audioinput');
}
function chooseMic(force = false) {
  return new Promise(async (resolve) => {
    let list; try { list = await micDevices(); } catch (e) { toast(e.message); return resolve(null); }
    if (!DESK || list.length <= 1) return resolve(list[0] ? list[0].deviceId : '');
    const last = store.get('mic', '');
    // Gespeichertes Mikrofon direkt nehmen – wechseln geht oben über „Mikrofon“
    if (!force && last && list.some(d => d.deviceId === last)) return resolve(last);
    sheet(`<h1 style="margin-top:0">🎙 ${L('Welches Mikrofon?', 'Which microphone?')}</h1>
      <p class="sub">${L('Wähle, worüber du sprechen möchtest – z. B. Headset oder Tischmikrofon.', 'Choose what you want to speak into – e.g. headset or desk microphone.')}</p>
      <div class="card">${list.map((d, i) => `<button class="list-item" data-mic="${esc(d.deviceId)}"><span class="gold">🎙</span><div class="grow"><b>${esc(d.label || L('Mikrofon ', 'Microphone ') + (i + 1))}</b>${d.deviceId === last ? `<small>${L('zuletzt benutzt', 'last used')}</small>` : ''}</div><span class="chev">›</span></button>`).join('')}</div>`);
    document.querySelectorAll('[data-mic]').forEach(b => b.onclick = () => { store.set('mic', b.dataset.mic); closeSheet(); resolve(b.dataset.mic); });
  });
}
const Rec = { r: null, chunks: [], stream: null };
async function toggleRecord(btn, onText) {
  if (Rec.r) { Rec.r.stop(); return; }
  if (!voiceKey()) { toast(L('Sprechen braucht den Stimmen-Schlüssel.', 'Speaking needs the voice key.')); return; }
  const dev = await chooseMic(); if (dev === null) return;
  try { Rec.stream = await navigator.mediaDevices.getUserMedia({ audio: dev ? { deviceId: { exact: dev } } : true }); }
  catch { toast(L('Mikrofon nicht verfügbar', 'Microphone not available')); return; }
  Rec.chunks = []; Rec.r = new MediaRecorder(Rec.stream);
  Rec.r.ondataavailable = e => e.data.size && Rec.chunks.push(e.data);
  Rec.r.onstop = async () => {
    Rec.stream.getTracks().forEach(t => t.stop()); btn.classList.remove('rec'); btn.innerHTML = btn.dataset.icon || '🎙'; Rec.r = null;
    const blob = new Blob(Rec.chunks, { type: Rec.chunks[0]?.type || 'audio/webm' });
    if (blob.size < 2000) return;
    toast(L('Verstehe …', 'Listening …'));
    try {
      const t = await sttBlob(blob);
      if (t) onText(t); else toast(L('Nichts verstanden – bitte noch einmal.', 'Didn’t catch that – please try again.'));
    } catch (e) { toast(L('Spracherkennung fehlgeschlagen: ', 'Speech recognition failed: ') + e.message); }
  };
  Rec.r.start(); btn.dataset.icon = btn.innerHTML; btn.classList.add('rec'); btn.innerHTML = '<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor"><rect x="6" y="6" width="12" height="12" rx="2"/></svg>';
  toast(L('Sprich jetzt – zum Beenden nochmal tippen.', 'Speak now – tap again to stop.'));
}

// ---------- Chat: an Seite ODER schwebendes Fenster, bleibt bis zum Schließen der App ----------
const chatBox = () => document.querySelector('#talk .chat') || document.querySelector('#kiPanel.open .chat') || document.querySelector('#main .chat');
renderChat = function () {
  const c = chatBox(); if (!c) return;
  c.innerHTML = KI.msgs.length ? KI.msgs.map((m, i) => bubble(m) + (m.role === 'model' && m.text && !(KI.busy && i === KI.msgs.length - 1) ? `<button class="say" data-say="${i}">🔊 ${L('Vorlesen', 'Read aloud')}</button>` : '')).join('')
    : `<div class="card"><div class="row">${I.cross}<b>${L('Willkommen bei der Bibel-KI', 'Welcome to the Bible AI')}</b></div>
    <p class="muted" style="font-size:.9em;margin:8px 0 14px">${L('Frag mich zur Bibel, zum Glauben oder zu deinen Sorgen – auch per Sprache 🎙.', 'Ask me about the Bible, faith or your worries – by voice too 🎙.')}</p>
    <div class="suggest">${(EN_MODE ? ['Does Jesus love me?', 'What is the burning bush about?', 'How can I learn to pray?', 'What does Easter mean?'] : ['Liebt Jesus mich?', 'Was hat es mit dem brennenden Dornbusch auf sich?', 'Wie kann ich beten lernen?', 'Was bedeutet Ostern?']).map(s => `<button data-s="${esc(s)}">${esc(s)}</button>`).join('')}</div></div>`;
  c.querySelectorAll('[data-s]').forEach(x => x.onclick = () => askKI(x.dataset.s));
  c.querySelectorAll('[data-say]').forEach(x => x.onclick = () => speak(KI.msgs[+x.dataset.say].text, L('Bibel-KI spricht …', 'Bible AI is speaking …')));
  scrollChat();
};
updateLast = function () { const c = chatBox(); if (!c) return; const els = c.querySelectorAll('.bubble'); const last = els[els.length - 1]; if (last) { last.innerHTML = md(KI.msgs[KI.msgs.length - 1].text); scrollChat(); } };
scrollChat = function () { const p = document.querySelector('#talk .t-body') || document.querySelector('#kiPanel.open .kp-body'); if (p) p.scrollTop = p.scrollHeight; else { const m = $('#main'); m.scrollTop = m.scrollHeight; } };
const _askKI = askKI;
askKI = async function (q) {
  if (KI.busy || !q.trim()) return;
  const live = S.autoRead && voiceKey() ? speakLive(L('Bibel-KI spricht …', 'Bible AI is speaking …')) : null;
  KI.onText = live ? live.feed : null;
  await _askKI(q); KI.onText = null; renderChat();
  const last = KI.msgs[KI.msgs.length - 1], ok = last && last.role === 'model' && last.text;
  if (live) { if (ok) live.end(last.text); else if (live.alive()) stopSpeak(); }
  else if (S.autoRead && ok) speak(last.text, L('Bibel-KI spricht …', 'Bible AI is speaking …'));
};
function composer(id) {
  return `<div class="composer2"><div class="c-pill"><textarea id="${id}Q" placeholder="${L('Frag die Bibel-KI …', 'Ask the Bible AI …')}" rows="1"></textarea>
    <button class="c-icon" id="${id}Mic" title="${L('Frage diktieren', 'Dictate your question')}" aria-label="${L('Frage diktieren', 'Dictate your question')}">${ICON_MIC}</button></div>
    <button class="c-talk" id="${id}Talk" title="${L('Gespräch mit der Bibel-KI', 'Talk with the Bible AI')}">${ICON_WAVE}<span>${L('Sprechen', 'Talk')}</span></button>
    <button class="c-send" id="${id}Send" aria-label="${L('Senden', 'Send')}" hidden>${ICON_UP}</button></div>`;
}
const ICON_MIC = '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>';
const ICON_WAVE = '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M4 10v4M8 7v10M12 4v16M16 7v10M20 10v4"/></svg>';
const ICON_UP = '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M12 19V5M5 12l7-7 7 7"/></svg>';
function bindComposer(id) {
  const q = $('#' + id + 'Q'), sendB = $('#' + id + 'Send'), talkB = $('#' + id + 'Talk');
  const upd = () => { const has = q.value.trim().length > 0; sendB.hidden = !has; talkB.hidden = has; q.style.height = 'auto'; q.style.height = Math.min(q.scrollHeight, 140) + 'px'; };
  const send = () => { const v = q.value; if (!v.trim()) return; q.value = ''; upd(); askKI(v); };
  sendB.onclick = send; talkB.onclick = talkMode; q.oninput = upd;
  q.onkeydown = e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } };
  $('#' + id + 'Mic').onclick = e => toggleRecord(e.currentTarget, t => askKI(t));
}
function micHeadBtn(id) { return DESK ? `<button class="btn small ghost" id="${id}" title="${L('Mikrofon wählen', 'Choose microphone')}">🎙 ${L('Mikrofon', 'Microphone')}</button>` : ''; }
function bindMicHead(id) { const b = $('#' + id); if (b) b.onclick = async () => { const d = await chooseMic(true); if (d !== null) toast(L('Mikrofon gespeichert', 'Microphone saved')); }; }
PAGES.ki = (opts = {}) => {
  closeKiPanel();
  $('#main').innerHTML = `<div class="page ki-page"><div class="row" style="justify-content:space-between"><div class="row">${I.cross}<h1 style="margin:0">${L('Bibel-KI', 'Bible AI')}</h1></div>
    <div class="row" style="gap:6px">${micHeadBtn('pgMicSel')}${KI.msgs.length ? `<button class="btn small ghost" id="newChat">${L('Neu', 'New')}</button>` : ''}</div></div>
    <p class="verse-quote">${L('„Bittet, so wird euch gegeben; suchet, so werdet ihr finden.“ – Matthäus 7,7', '“Ask, and it shall be given you; seek, and ye shall find.” – Matthew 7:7')}</p>
    <div class="chat"></div>${composer('pg')}</div>`;
  renderChat(); bindComposer('pg'); bindMicHead('pgMicSel');
  const n = $('#newChat'); if (n) n.onclick = () => { KI.msgs = []; PAGES.ki(); };
  if (opts.ask) askKI(opts.ask);
};

// ---------- Schwebender Knopf mit dem Kopf von Jesus ----------
const HEAD_CSS = 'background-size:564.7% auto;background-position:45.6% 28.1%';
async function headStyle(el) {
  const src = typeof paintingSrc === 'function' ? await paintingSrc('photo_hofmann_gethsemane') : null;
  if (src) el.style.cssText += `;background-image:url('${src}');${HEAD_CSS}`; else el.textContent = '✝';
}
function kiFab() {
  let f = $('#kiFab');
  const show = S.kiIcon && !document.documentElement.classList.contains('widget');
  if (!show) { if (f) f.remove(); return; }
  if (f) return;
  f = document.createElement('button'); f.id = 'kiFab'; f.title = L('Bibel-KI', 'Bible AI'); f.setAttribute('aria-label', L('Bibel-KI öffnen', 'Open Bible AI'));
  document.body.appendChild(f); headStyle(f);
  const pos = store.get('fabPos', { x: 0.92, y: 0.8 });
  const place = (x, y) => { const h = Math.round(32 * S.fabSize); f.style.left = `calc(${x * 100}% - ${h}px)`; f.style.top = `calc(${y * 100}% - ${h}px)`; };
  place(pos.x, pos.y); applyFabSize();
  let drag = null;
  f.onpointerdown = e => { drag = { sx: e.clientX, sy: e.clientY, moved: false }; f.setPointerCapture(e.pointerId); };
  f.onpointermove = e => {
    if (!drag) return;
    if (Math.hypot(e.clientX - drag.sx, e.clientY - drag.sy) > 6) drag.moved = true;
    if (!drag.moved) return;
    const x = Math.min(0.97, Math.max(0.03, e.clientX / innerWidth)), y = Math.min(0.96, Math.max(0.06, e.clientY / innerHeight));
    place(x, y); drag.x = x; drag.y = y;
    let z = $('#fabTrash'); if (!z) { z = document.createElement('div'); z.id = 'fabTrash'; z.textContent = L('✕ Hierher ziehen zum Ausblenden', '✕ Drag here to hide'); document.body.appendChild(z); }
    z.classList.toggle('hot', e.clientY > innerHeight - 90);
  };
  f.onpointerup = e => {
    const z = $('#fabTrash'), hot = z && z.classList.contains('hot'); if (z) z.remove();
    if (drag && drag.moved) {
      if (hot) { S.kiIcon = false; store.set('kiIcon', false); f.remove(); syncKiTab(); toast(L('KI-Knopf ausgeblendet – in Mehr → Bibel-KI & Stimme wieder einschalten.', 'AI button hidden – turn it back on in More → Bible AI & voice.')); }
      else store.set('fabPos', { x: drag.x, y: drag.y });
    } else openKiPanel();
    drag = null;
  };
}
// ---------- Gespräch: freihändig – hört zu, merkt Sprechpausen, antwortet ----------
async function sttBlob(blob) {
  if (azKey()) { try { return await azSTT(blob); } catch (e) { if (!elKey()) throw e; } }
  const fd = new FormData(); fd.append('file', blob, 'frage.webm'); fd.append('model_id', 'scribe_v1'); fd.append('language_code', EN_MODE ? 'en' : 'de');
  const r = await fetch('https://api.elevenlabs.io/v1/speech-to-text', { method: 'POST', headers: { 'xi-api-key': elKey() }, body: fd });
  if (!r.ok) throw new Error('HTTP ' + r.status);
  return ((await r.json()).text || '').replace(/\([^)]*\)/g, '').trim();
}
async function talkMode() {
  stopSpeak(); closeKiPanel();
  if (!voiceKey()) { toast(L('Gespräch braucht den Stimmen-Schlüssel.', 'Talk mode needs the voice key.')); return; }
  const dev = await chooseMic(); if (dev === null) return;
  let stream;
  try { stream = await navigator.mediaDevices.getUserMedia({ audio: dev ? { deviceId: { exact: dev }, echoCancellation: true, noiseSuppression: true } : { echoCancellation: true, noiseSuppression: true } }); }
  catch { toast(L('Mikrofon nicht verfügbar – bitte in den Windows-/Systemeinstellungen erlauben.', 'Microphone not available – please allow it in system settings.')); return; }
  let o = $('#talk'); if (o) o.remove();
  o = document.createElement('div'); o.id = 'talk';
  o.className = 'call';
  const ic = (d, w = 22) => `<svg viewBox="0 0 24 24" width="${w}" height="${w}" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
  const IC = { log: ic('<path d="M21 12a8 8 0 0 1-11.6 7.1L4 20l1-4.6A8 8 0 1 1 21 12z"/>'), min: ic('<path d="M6 9l6 6 6-6"/>'),
    mic: ic('<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>'), micOff: ic('<path d="M3 3l18 18M9 9v2a3 3 0 0 0 5 2.2M15 9.3V6a3 3 0 0 0-5.7-1.3M5 11a7 7 0 0 0 11.5 5.4M19 11a7 7 0 0 1-.6 2.8M12 18v3"/>'),
    pause: ic('<path d="M8 5v14M16 5v14"/>'), play: ic('<path d="M7 4l13 8-13 8z"/>'), stop: ic('<rect x="6" y="6" width="12" height="12" rx="2"/>'),
    key: ic('<rect x="2" y="6" width="20" height="12" rx="2"/><path d="M6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10"/>'), end: ic('<path d="M3 15.5c5-4.7 13-4.7 18 0l-2.3 2.3-3.4-1.8v-2.6a12 12 0 0 0-6.6 0V16l-3.4 1.8z"/>', 28) };
  o.innerHTML = `<div class="call-top"><button class="call-ic" id="tLog" aria-label="${L('Verlauf', 'Transcript')}">${IC.log}</button>
      <div class="call-title"><b>${L('Bibel-KI', 'Bible AI')}</b><small id="tTime">0:00</small></div>
      <button class="call-ic" id="tMin" aria-label="${L('Beenden', 'End')}">${IC.min}</button></div>
    <div class="call-mid"><button class="call-avatar t-face" aria-label="${L('Sprechen oder unterbrechen', 'Speak or interrupt')}"><i class="ring r1"></i><i class="ring r2"></i><i class="ring r3"></i><span class="orb"><span>✝</span></span></button>
      <div class="call-state t-state"></div>
      <div class="call-caps"><div class="cap-q"></div><div class="cap-a"></div></div></div>
    <div class="call-type" hidden><input class="field" id="tQ" placeholder="${L('Frage tippen …', 'Type a question …')}"><button class="c-send" id="tSend" aria-label="${L('Senden', 'Send')}">${ICON_UP}</button></div>
    <div class="call-ctrls">
      <div><button class="call-btn" id="tMute">${IC.mic}</button><small id="tMuteL">${L('Mikro', 'Mic')}</small></div>
      <div><button class="call-btn" id="tPause">${IC.pause}</button><small>${L('Pause', 'Pause')}</small></div>
      <div><button class="call-btn" id="tStop">${IC.stop}</button><small>${L('Stopp', 'Stop')}</small></div>
      <div><button class="call-btn" id="tType">${IC.key}</button><small>${L('Tippen', 'Type')}</small></div>
      <div><button class="call-btn end" id="tEnd" aria-label="${L('Gespräch beenden', 'End conversation')}">${IC.end}</button><small>${L('Beenden', 'End')}</small></div></div>
    <div class="call-log" hidden><div class="call-log-head"><b>${L('Verlauf', 'Transcript')}</b><button class="btn small ghost" id="tLogX">✕</button></div><div class="chat"></div></div>`;
  document.body.appendChild(o); renderChat();
  const t0 = Date.now(), timer = setInterval(() => { const x = Math.floor((Date.now() - t0) / 1000); const el = $('#tTime'); if (el) el.textContent = Math.floor(x / 60) + ':' + String(x % 60).padStart(2, '0'); }, 1000);
  const caps = () => { const u = [...KI.msgs].reverse().find(m => m.role === 'user'), a = [...KI.msgs].reverse().find(m => m.role === 'model');
    o.querySelector('.cap-q').textContent = u ? '„' + u.text + '“' : ''; o.querySelector('.cap-a').innerHTML = a ? md(a.text) : ''; };
  caps();
  const T = { turn: 0, mode: 'idle', muted: false, rec: null, chunks: [], spoke: false, last: 0, start: 0, closed: false };
  const ctx = new (window.AudioContext || window.webkitAudioContext)();
  const an = ctx.createAnalyser(); an.fftSize = 1024; ctx.createMediaStreamSource(stream).connect(an);
  const buf = new Float32Array(an.fftSize);
  const LABEL = { listen: L('Sprich einfach', 'Just speak'), hear: L('Ich höre dich …', 'Listening to you …'), think: L('Denkt nach …', 'Thinking …'),
    speak: L('Antwortet … (Kreis antippen zum Unterbrechen)', 'Answering … (tap the circle to interrupt)'), paused: L('Pausiert', 'Paused'), muted: L('Mikrofon stumm', 'Microphone muted'), idle: '' };
  const btns = () => {
    $('#tMute').innerHTML = T.muted ? IC.micOff : IC.mic; $('#tMute').classList.toggle('on', T.muted); $('#tMuteL').textContent = T.muted ? L('Stumm', 'Muted') : L('Mikro', 'Mic');
    const sp = T.mode === 'speak' || T.mode === 'paused';
    $('#tPause').innerHTML = T.mode === 'paused' ? IC.play : IC.pause; $('#tPause').classList.toggle('on', T.mode === 'paused'); $('#tPause').disabled = !sp; $('#tStop').disabled = !(sp || T.mode === 'think');
  };
  const st = mode => { T.mode = mode; o.className = 'call ' + mode; o.querySelector('.t-state').textContent = LABEL[mode] || ''; btns(); caps(); };
  const listen = () => {
    if (T.closed) return;
    if (T.muted) { st('muted'); return; }
    T.spoke = false; T.start = Date.now(); T.chunks = [];
    T.rec = new MediaRecorder(stream); T.rec.ondataavailable = e => e.data.size && T.chunks.push(e.data);
    T.rec.onstop = onRecStop; T.rec.start(250);
    st('listen');
  };
  const finish = () => { if (T.rec && T.rec.state !== 'inactive') T.rec.stop(); };
  const halt = () => { T.turn++; if (KI.busy) { KI.stopped = true; if (KI.ctl) KI.ctl.abort(); } stopSpeak(); };
  const answer = async q => {
    const turn = ++T.turn, mine = () => !T.closed && turn === T.turn;
    st('think');
    for (let i = 0; KI.busy && i < 100; i++) await new Promise(r => setTimeout(r, 30));
    if (!mine()) return;
    const live = speakLive(L('Bibel-KI antwortet …', 'Bible AI is answering …'), () => { if (mine()) st('speak'); });
    KI.onText = t => { if (mine()) { live.feed(t); caps(); } };
    await _askKI(q); if (!mine()) return;
    KI.onText = null; renderChat(); caps();
    const last = KI.msgs[KI.msgs.length - 1];
    if (last && last.role === 'model' && last.text) await live.end(last.text);
    if (mine()) listen();
  };
  async function onRecStop() {
    const had = T.spoke; T.rec = null;
    if (T.closed || T.muted || T.mode === 'think' || T.mode === 'speak') return;
    if (!had) { listen(); return; }
    const blob = new Blob(T.chunks, { type: T.chunks[0]?.type || 'audio/webm' });
    st('think'); const turn = T.turn;
    let q = '';
    try { q = await sttBlob(blob); } catch (e) { toast(L('Spracherkennung fehlgeschlagen: ', 'Speech recognition failed: ') + e.message); }
    if (T.closed || turn !== T.turn) return;   // inzwischen unterbrochen oder getippt
    if (!q) { listen(); return; }
    answer(q);
  }
  const loop = () => {
    if (T.closed) return;
    if (T.mode === 'listen' && T.rec) {
      an.getFloatTimeDomainData(buf); let sum = 0; for (const v of buf) sum += v * v;
      const rms = Math.sqrt(sum / buf.length), now = Date.now();
      if (rms > 0.02) { T.spoke = true; T.last = now; if (!o.classList.contains('hear')) { o.classList.add('hear'); o.querySelector('.t-state').textContent = LABEL.hear; } }
      else if (o.classList.contains('hear')) { o.classList.remove('hear'); o.querySelector('.t-state').textContent = LABEL.listen; }
      if (T.spoke && now - T.last > 900) finish();
      else if (!T.spoke && now - T.start > 30000) finish();
    }
    requestAnimationFrame(loop);
  };
  const close = () => { T.closed = true; KI.onText = null; clearInterval(timer); finish(); halt(); stream.getTracks().forEach(t => t.stop()); ctx.close(); o.remove(); renderChat(); };
  $('#tEnd').onclick = close; $('#tMin').onclick = close;
  const log = o.querySelector('.call-log');
  $('#tLog').onclick = () => { log.hidden = false; renderChat(); }; $('#tLogX').onclick = () => { log.hidden = true; };
  const typeBox = o.querySelector('.call-type');
  $('#tType').onclick = () => { typeBox.hidden = !typeBox.hidden; $('#tType').classList.toggle('on', !typeBox.hidden); if (!typeBox.hidden) { T.spoke = false; finish(); setTimeout(() => $('#tQ').focus(), 30); } else listen(); };
  document.addEventListener('keydown', function escCall(e) { if (T.closed) return document.removeEventListener('keydown', escCall); if (e.key === 'Escape' && log.hidden) close(); });
  o.querySelector('.t-face').onclick = () => {
    if (T.mode === 'speak' || T.mode === 'paused') { halt(); T.mode = 'idle'; listen(); }
    else if (T.mode === 'listen') { if (T.spoke) finish(); }
    else if (T.mode === 'muted') { T.muted = false; listen(); }
  };
  $('#tMute').onclick = () => {
    T.muted = !T.muted;
    if (T.muted) { if (T.mode === 'listen') { T.spoke = false; finish(); st('muted'); } else btns(); }
    else if (T.mode === 'muted') listen(); else btns();
  };
  $('#tPause').onclick = () => {
    if (!Speech.audio) return;
    if (T.mode === 'speak') { Speech.audio.pause(); st('paused'); }
    else if (T.mode === 'paused') { Speech.audio.play(); st('speak'); }
  };
  $('#tStop').onclick = () => { if (['speak', 'paused', 'think'].includes(T.mode)) { halt(); T.mode = 'idle'; listen(); } };
  const sendTyped = () => { const i = $('#tQ'), q = i.value.trim(); if (!q) return; i.value = ''; T.spoke = false; finish(); halt(); typeBox.hidden = true; $('#tType').classList.remove('on'); answer(q); };
  $('#tSend').onclick = sendTyped; $('#tQ').onkeydown = e => { if (e.key === 'Enter') { e.preventDefault(); sendTyped(); } };
  loop();
  // Begrüßung einmal pro Sitzung – steht auch im gemeinsamen Verlauf
  if (!window._talkGreeted) {
    window._talkGreeted = true;
    const g = L('Friede sei mit dir. Ich bin die Bibel-KI. Was liegt dir heute auf dem Herzen?', 'Peace be with you. I am the Bible AI. What is on your heart today?');
    KI.msgs.push({ role: 'model', text: g }); renderChat(); st('speak');
    await speak(g, L('Begrüßung', 'Greeting'));
    if (!T.closed && ['speak', 'paused'].includes(T.mode)) listen();
  } else listen();
}
function openKiPanel(ask) {
  if (tab === 'ki') return;
  let p = $('#kiPanel');
  if (!p) {
    p = document.createElement('div'); p.id = 'kiPanel';
    p.innerHTML = `<div class="kp-head"><span class="kp-face"></span><b class="grow">${L('Bibel-KI', 'Bible AI')}</b>${micHeadBtn('kpMicSel')}<button class="btn small ghost" id="kpNew">${L('Neu', 'New')}</button><button class="btn small ghost" id="kpClose" aria-label="${L('Schließen', 'Close')}">✕</button></div>
      <div class="kp-body"><div class="chat"></div></div>${composer('kp')}`;
    document.body.appendChild(p); headStyle(p.querySelector('.kp-face'));
    $('#kpClose').onclick = closeKiPanel; bindMicHead('kpMicSel'); $('#kpNew').onclick = () => { KI.msgs = []; renderChat(); };
    bindComposer('kp');
  }
  p.classList.add('open'); renderChat(); setTimeout(() => $('#kpQ') && $('#kpQ').focus(), 50);
  if (ask) askKI(ask);
}
function closeKiPanel() { const p = $('#kiPanel'); if (p) p.classList.remove('open'); }
const _go = go;
go = function (t, opts, fromBack) {
  if (t === 'ki' && S.kiIcon && !(opts && opts.page)) { openKiPanel(opts && opts.ask); return; }
  closeKiPanel(); return _go(t, opts, fromBack);
};

// ---------- Vorlese-Knöpfe in Bibel, Gebet und Vers des Tages ----------
function addReadButtons() {
  const v = document.querySelector('#main .verses');
  if (v && !$('#readCh')) {
    const b = document.createElement('button'); b.id = 'readCh'; b.className = 'btn small ghost read-btn'; b.textContent = '🔊 ' + L('Kapitel vorlesen', 'Read chapter aloud');
    b.onclick = () => { const h = document.querySelector('#main .bible-head h1, #main h1'); speak([...v.querySelectorAll('p, .v, span.vt')].map(x => x.innerText.replace(/^\d+\s*/, '')).join(' ') || v.innerText, h ? h.innerText : ''); };
    v.before(b);
  }
  const pt = document.querySelector('#sheet:not([hidden]) .prayer-text');
  if (pt && !document.querySelector('#sheet .read-prayer')) {
    const b = document.createElement('button'); b.className = 'btn small ghost read-btn read-prayer'; b.textContent = '🔊 ' + L('Gebet vorlesen', 'Read prayer aloud');
    b.onclick = () => speak(pt.innerText); pt.before(b);
  }
  const vd = document.querySelector('#main .hero .text');
  if (vd && !$('#readVerse')) {
    const b = document.createElement('button'); b.id = 'readVerse'; b.className = 'btn small ghost read-btn'; b.textContent = '🔊';
    b.title = L('Vers vorlesen', 'Read verse aloud'); b.onclick = e => { e.stopPropagation(); speak(vd.innerText); }; vd.after(b);
  }
}
new MutationObserver(() => { clearTimeout(addReadButtons.t); addReadButtons.t = setTimeout(addReadButtons, 120); })
  .observe(document.body, { childList: true, subtree: true });

// ---------- Propheten-Quiz: 100 Fragen über Jesus ----------
let PQ = null;
async function pq() { if (!PQ) PQ = await prophetPool(); return PQ; }
const PQ_BADGES = [[90, '🏆', L('Prophet in Gold', 'Gold prophet')], [75, '🥈', L('Prophet in Silber', 'Silver prophet')], [50, '🥉', L('Prophet in Bronze', 'Bronze prophet')]];
function pqBadge(n) { return PQ_BADGES.find(b => n >= b[0]); }
const PQ_REWARDS = [[90, 50], [80, 40], [70, 30], [60, 20], [50, 10], [40, 5]];
function pqSeeds(n) { const r = PQ_REWARDS.find(x => n >= x[0]); return r ? r[1] : 0; }
PAGES.prophet = async () => {
  const all = await pq(), st = store.get('pq', null), best = store.get('pqBest', 0), bb = pqBadge(best);
  const play = () => {
    const s = store.get('pq');
    if (!s || s.i >= s.order.length) return result();
    const q = all[s.order[s.i]], opts = EN_MODE ? q.o_en : q.o, ref = EN_MODE ? q.r_en : q.r;
    const picked = s.pick;
    $('#main').innerHTML = `<div class="page"><button class="btn small ghost back-btn" id="back">‹ ${L('Propheten-Quiz', 'Prophet quiz')}</button>
      <div class="row" style="justify-content:space-between"><b class="muted">${L('Frage', 'Question')} ${s.i + 1} / 100</b><b class="gold">${s.score} ✓</b></div>
      <div class="bar" style="margin:8px 0 14px"><i style="width:${s.i}%"></i></div>
      <h2 style="margin:0 0 12px;font-size:1.35em">${esc(EN_MODE ? q.q_en : q.q)}</h2>
      <div class="card">${s.ord.map(k => `<button class="list-item ${picked !== null ? (k === 0 ? 'right' : k === picked ? 'wrong' : '') : ''}" data-k="${k}" ${picked !== null ? 'disabled' : ''}><div class="grow"><b>${esc(opts[k])}</b></div></button>`).join('')}</div>
      ${picked !== null ? `<div class="card"><b class="${picked === 0 ? 'ok' : 'gold'}">${picked === 0 ? L('✔ Richtig!', '✔ Correct!') : L('✘ Richtig ist: ', '✘ The answer is: ') + esc(opts[0])}</b></div>
        <button class="btn ghost full" id="pqRead" style="margin-bottom:8px">📖 ${L('Nachlesen', 'Read')}: ${esc(ref)}</button><button class="btn full" id="pqNext">${s.i + 1 < 100 ? L('Weiter', 'Next') : L('Ergebnis', 'Result')}</button>` : ''}</div>`;
    $('#back').onclick = () => PAGES.prophet();
    pickConfirm(document.querySelectorAll('[data-k]'), b => { s.pick = +b.dataset.k; if (s.pick === 0) s.score++; store.set('pq', s); play(); });
    const r = $('#pqRead'); if (r) r.onclick = () => { const p = findPassage(q.r); if (p) showPassage(p); };
    const n = $('#pqNext'); if (n) n.onclick = () => { s.i++; s.pick = null; s.ord = [0, 1, 2, 3].sort(() => Math.random() - 0.5); store.set('pq', s); play(); };
  };
  const result = () => {
    const s = store.get('pq'); const sc = s ? s.score : 0, b = pqBadge(sc);
    if (sc > store.get('pqBest', 0)) store.set('pqBest', sc);
    if (b) { const got = store.get('pqBadges', []); if (!got.includes(b[0])) { got.push(b[0]); store.set('pqBadges', got); toast(b[1] + ' ' + b[2]); } }
    store.set('pq', null);
    const pts = pqSeeds(sc), earned = pts > 0 && window.Game && Game.award(pts, 'pq.' + Game.today(), 'quiz');
    $('#main').innerHTML = `<div class="page"><h1>${L('Propheten-Quiz geschafft!', 'Prophet quiz complete!')}</h1>
      <div class="card" style="text-align:center;padding:26px"><div style="font-size:3em">${b ? b[1] : '🙏'}</div><h2 style="margin:8px 0">${sc} / 100</h2>
      <p class="muted">${b ? b[2] : L('Noch kein Abzeichen – ab 50 richtigen gibt es Bronze. Versuch es gleich nochmal!', 'No badge yet – 50 correct earns bronze. Try again!')}</p>
      ${earned ? `<p class="ok" style="font-size:1.2em;font-weight:700">+${pts} ${L('Senfkörner', 'mustard seeds')}</p>` : pts ? `<p class="fine">${L('Senfkörner gibt es einmal am Tag – morgen wieder.', 'Seeds are given once a day – again tomorrow.')}</p>` : ''}</div>
      <button class="btn full" id="again">${L('Nochmal spielen', 'Play again')}</button><button class="btn ghost full" id="toW" style="margin-top:8px">${L('Zurück zu Wachsen', 'Back to Grow')}</button></div>`;
    $('#again').onclick = () => start(); $('#toW').onclick = () => go('wachsen');
  };
  const start = () => { store.set('pq', { order: all.map((_, i) => i).sort(() => Math.random() - 0.5).slice(0, 100), i: 0, score: 0, pick: null, ord: [0, 1, 2, 3].sort(() => Math.random() - 0.5) }); play(); };
  const got = store.get('pqBadges', []);
  $('#main').innerHTML = `<div class="page"><button class="btn small ghost back-btn" id="back">‹ ${L('Wachsen', 'Grow')}</button>
    <h1>📜 ${L('Propheten-Quiz', 'Prophet quiz')}</h1><p class="sub">${L(`Das größte Quiz der App: ${all.length} Fragen über Jesus und die Propheten, je Runde 100 davon. Jederzeit spielbar.`, `The biggest quiz in the app: ${all.length} questions about Jesus and the prophets, 100 per round. Play any time.`)}</p>
    <div class="card"><div class="row" style="justify-content:space-between"><span>${L('Bestes Ergebnis', 'Best score')}</span><b class="gold">${best} / 100 ${bb ? bb[1] : ''}</b></div>
      <div class="row" style="gap:14px;margin-top:12px;justify-content:center">${PQ_BADGES.slice().reverse().map(b => `<div style="text-align:center;opacity:${got.includes(b[0]) ? 1 : .3}"><div style="font-size:2em">${b[1]}</div><small>${b[2]}<br>${L('ab', 'from')} ${b[0]}</small></div>`).join('')}</div></div>
    <div class="card"><b>${L('Senfkörner je Runde (einmal am Tag)', 'Mustard seeds per round (once a day)')}</b>
      <div class="row" style="gap:6px;margin-top:10px">${PQ_REWARDS.map(r => `<div style="flex:1;text-align:center;padding:8px 0;border-radius:10px;background:color-mix(in srgb,var(--gold) 12%,transparent)"><small class="muted">${r[0]}+</small><br><b class="gold">+${r[1]}</b></div>`).join('')}</div></div>
    <p class="fine">${L('Abzeichen: Bronze ab 50, Silber ab 75, Gold ab 90 richtigen Antworten. Jede Runde zieht 100 von ' + all.length + ' Fragen.', 'Badges: bronze from 50, silver from 75, gold from 90 correct answers. Each round draws 100 of ' + all.length + ' questions.')}</p>
    ${st && st.i < 100 ? `<button class="btn full" id="cont">${L('Weiterspielen', 'Continue')} (${L('Frage', 'question')} ${st.i + 1})</button><button class="btn ghost full" id="new" style="margin-top:8px">${L('Neu beginnen', 'Start over')}</button>`
      : `<button class="btn full" id="new">${L('Quiz starten', 'Start quiz')}</button>`}
    ${best || got.length ? `<button class="btn ghost full" id="pqReset" style="margin-top:8px;color:var(--rose,#e3a6a6)">↺ ${L('Fortschritt löschen und neu anfangen', 'Delete progress and start over')}</button>` : ''}</div>`;
  $('#back').onclick = () => go('wachsen');
  $('#new').onclick = start; const c = $('#cont'); if (c) c.onclick = play;
  const rs = $('#pqReset'); if (rs) rs.onclick = () => { if (confirm(L('Bestes Ergebnis und Abzeichen löschen?', 'Delete best score and badges?'))) { store.set('pqBest', 0); store.set('pqBadges', []); store.set('pq', null); start(); } };
};
const _wachsen = PAGES.wachsen;
PAGES.wachsen = async (...a) => {
  await _wachsen(...a);
  const q = $('#quizBtn'); if (!q || $('#pqBtn')) return;
  const t = document.createElement('button'); t.className = 'tile'; t.id = 'pqBtn'; t.style.setProperty('--tint', '#E6BE85');
  const best = store.get('pqBest', 0), b = pqBadge(best);
  t.innerHTML = `<span class="dot">📜</span><div><b>${L('Propheten-Quiz', 'Prophet quiz')}</b><br><small>${L('462 Fragen – das größte Quiz', '462 questions – the biggest quiz')}${best ? ' · ' + best + '/100 ' + (b ? b[1] : '') : ''}</small></div>`;
  t.onclick = () => go('prophet'); q.after(t);
};

// ---------- „Mehr“ aufgeräumt: Darstellung als eigene Seite ----------
const _mehrAll = PAGES.mehr;
let inDarst = false;
const DARST = ['Darstellung', 'Farbthema', 'Schrift der Bibel', 'Appearance', 'Color theme', 'Bible font'];
const isDarst = h => { const t = h.textContent.trim(); return DARST.includes(t) || t.startsWith('Schriftart der App') || t.startsWith('App font'); };
function pruneSections(keep) {
  const kids = [...document.querySelectorAll('#main .page > *')];
  let cur = null;
  for (const el of kids) {
    if (el.tagName === 'H1') continue;
    if (el.tagName === 'H2') cur = isDarst(el) ? 'd' : 'o';
    const sec = cur || 'o';
    if (el.id === 'kiLink') { el.remove(); continue; }
    if (keep === 'd' ? sec !== 'd' : sec === 'd') el.remove();
  }
}
let inVoice = false, trFoldOpen = false;
const subHead = (title, sub) => {
  const h1 = document.querySelector('#main h1'); h1.textContent = title;
  const b = document.createElement('button'); b.className = 'btn small ghost back-btn'; b.id = 'back'; b.textContent = '‹ ' + L('Mehr', 'More');
  b.onclick = () => { inDarst = false; inVoice = false; PAGES.mehr(); }; h1.before(b);
  if (sub) { const p = document.createElement('p'); p.className = 'sub'; p.textContent = sub; h1.after(p); }
};
const rangeRow = (id, label, val, min, max, step, shown, lo, hi) => `<div class="set-block"><div class="set-row"><span>${label}</span><b id="${id}V">${shown}</b></div>
  <input type="range" class="range" id="${id}" min="${min}" max="${max}" step="${step}" value="${val}">
  <div class="row range-ends"><span>${lo}</span><span>${hi}</span></div></div>`;
PAGES.mehr = async (opts) => {
  if (opts && opts.darst) inDarst = true;
  if (opts && opts.voice) inVoice = true;
  await _mehrAll();
  const h1 = document.querySelector('#main h1');
  if (inVoice) {
    // ---------- Unterseite: Bibel-KI & Stimme ----------
    [...document.querySelectorAll('#main .page > *')].forEach(el => { if (el.tagName !== 'H1') el.remove(); });
    subHead(L('Bibel-KI & Stimme', 'Bible AI & voice'), L('Wie die Bibel-KI aussieht, spricht und zuhört.', 'How the Bible AI looks, speaks and listens.'));
    const vSel = (k, list, cur) => `<select class="field" id="${k}">${list.map(([id, n]) => `<option value="${id}" ${id === cur ? 'selected' : ''}>${esc(n)}</option>`).join('')}</select>`;
    const box = document.createElement('div');
    box.innerHTML = `<h2>${L('Bibel-KI', 'Bible AI')}</h2><div class="card set-card">
        <div class="set-row"><span>${L('Schwebender Jesus-Knopf', 'Floating Jesus button')}<small>${L('Die Bibel-KI findest du auch ganz oben unter „Mehr“', 'The Bible AI is also at the very top of “More”')}</small></span>${sw('swFab', S.kiIcon)}</div>
        <div class="set-row"><span>${L('Antworten automatisch vorlesen', 'Read answers aloud automatically')}</span>${sw('swAuto2', S.autoRead)}</div>
        <button class="list-item" id="openTalk"><span class="gold">〰</span><div class="grow"><b>${L('Gespräch starten', 'Start a conversation')}</b><small>${L('Sprechen und Antworten hören', 'Speak and hear the answers')}</small></div><span class="chev">›</span></button></div>
      <h2>${L('Stimme', 'Voice')}</h2><div class="card set-card">
        <div class="set-block"><span class="lbl">${L('Sprache der Stimme', 'Voice language')}</span>
          <div class="seg" id="vAct">${[['auto', L('Automatisch', 'Automatic')], ['de', 'Deutsch'], ['en', 'English']].map(([v, n]) => `<button data-v="${v}" class="${v === S.voiceActive ? 'on' : ''}">${n}</button>`).join('')}</div>
          <small class="fine">${L('Automatisch = wie die App-Sprache', 'Automatic = same as the app language')}</small></div>
        <div class="set-block"><span class="lbl">${L('Deutsche Stimme', 'German voice')}</span>${vSel('vDe', VOICES_AZ.de, S.azDe)}</div>
        <div class="set-block"><span class="lbl">${L('Englische Stimme (US)', 'English voice (US)')}</span>${vSel('vEn', VOICES_AZ.en, S.azEn)}</div>
        <small class="fine">${azKey() ? L('Stimmen von Microsoft Azure', 'Voices by Microsoft Azure') : L('Kein Stimmen-Schlüssel – es spricht die Gerätestimme.', 'No voice key – the device voice is used.')}</small>
        ${rangeRow('vVol', L('Lautstärke', 'Volume'), S.vol, 0.1, 1, 0.05, Math.round(S.vol * 100) + ' %', '🔈', '🔊')}
        ${rangeRow('vRate', L('Sprechtempo', 'Speaking speed'), S.rate, 0.75, 1.25, 0.05, Math.round(S.rate * 100) + ' %', L('langsamer', 'slower'), L('schneller', 'faster'))}
        <div class="row" style="gap:8px;margin-top:10px;flex-wrap:wrap"><button class="btn small" id="vTest">🔊 ${L('Stimme testen', 'Test voice')}</button>${DESK ? `<button class="btn small ghost" id="micSel">🎙 ${L('Mikrofon wählen', 'Choose microphone')}</button>` : ''}</div>
        ${voiceKey() ? '' : `<p class="fine">${L('Hinweis: In dieser Version ist kein Stimmen-Schlüssel eingebaut – Vorlesen und Sprechen sind aus.', 'Note: no voice key is built into this version – reading aloud and speaking are off.')}</p>`}</div>`;
    $('#main .page').appendChild(box);
    $('#swFab').onclick = () => { S.kiIcon = !S.kiIcon; store.set('kiIcon', S.kiIcon); syncKiTab(); kiFab(); PAGES.mehr(); };
    $('#swAuto2').onclick = () => { S.autoRead = !S.autoRead; store.set('autoRead', S.autoRead); PAGES.mehr(); };
    $('#openTalk').onclick = () => talkMode();
    document.querySelectorAll('#vAct [data-v]').forEach(b => b.onclick = () => { S.voiceActive = b.dataset.v; store.set('voiceActive', S.voiceActive); document.querySelectorAll('#vAct [data-v]').forEach(x => x.classList.toggle('on', x === b)); });
    $('#vDe').onchange = e => { S.azDe = e.target.value; store.set('azDe', S.azDe); };
    $('#vEn').onchange = e => { S.azEn = e.target.value; store.set('azEn', S.azEn); };
    $('#vVol').oninput = e => { S.vol = +e.target.value; store.set('vol', S.vol); $('#vVolV').textContent = Math.round(S.vol * 100) + ' %'; if (Speech.audio) Speech.audio.volume = S.vol; };
    $('#vRate').oninput = e => { S.rate = +e.target.value; store.set('rate', S.rate); $('#vRateV').textContent = Math.round(S.rate * 100) + ' %'; if (Speech.audio && !azKey()) Speech.audio.playbackRate = S.rate; };
    $('#vTest').onclick = () => speak(L('Der Herr ist mein Hirte, mir wird nichts mangeln.', 'The Lord is my shepherd; I shall not want.'), L('Stimme testen', 'Testing voice'));
    const ms = $('#micSel'); if (ms) ms.onclick = async () => { const d = await chooseMic(true); if (d !== null) toast(L('Mikrofon gespeichert', 'Microphone saved')); };
    return;
  }
  if (inDarst) {
    // ---------- Unterseite: Darstellung ----------
    pruneSections('d');
    subHead(L('Darstellung', 'Appearance'), L('Sprache, Farben, Schriften und Größen.', 'Language, colors, fonts and sizes.'));
    const first = document.querySelector('#main .page h2'); if (first) first.textContent = L('Allgemein', 'General');
    const fb = document.createElement('div');
    fb.innerHTML = `<h2>${L('Größen', 'Sizes')}</h2><div class="card set-card">
      ${rangeRow('imgSz', L('Größe der Bilder', 'Size of pictures'), S.imgSize, 0.7, 1.3, 0.05, Math.round(S.imgSize * 100) + ' %', L('kleiner', 'smaller'), L('größer', 'larger'))}
      ${rangeRow('fabSz', L('Größe des Jesus-Knopfs', 'Size of the Jesus button'), S.fabSize, 0.6, 1.6, 0.05, Math.round(S.fabSize * 100) + ' %', L('ganz klein', 'tiny'), L('groß', 'large'))}</div>`;
    $('#main .page').appendChild(fb);
    $('#imgSz').oninput = e => { S.imgSize = +e.target.value; store.set('imgSize', S.imgSize); $('#imgSzV').textContent = Math.round(S.imgSize * 100) + ' %'; applyImgSize(); };
    $('#fabSz').oninput = e => { S.fabSize = +e.target.value; store.set('fabSize', S.fabSize); $('#fabSzV').textContent = Math.round(S.fabSize * 100) + ' %'; applyFabSize(); };
    return;
  }
  // ---------- Übersicht ----------
  pruneSections('o');
  const box = document.createElement('div');
  box.innerHTML = `<h2>${L('Einstellungen', 'Settings')}</h2><div class="card">
      <button class="list-item" id="toDarst"><span class="set-ic" style="--c:#E6BE85">🎨</span><div class="grow"><b>${L('Darstellung', 'Appearance')}</b><small>${L('Sprache, Hell/Dunkel, Farben, Schriften, Bildgröße', 'Language, light/dark, colors, fonts, picture size')}</small></div><span class="chev">›</span></button>
      <button class="list-item" id="toCalSync"><span class="set-ic" style="--c:#8FC9A0">📅</span><div class="grow"><b>${L('Kalender-Sync', 'Calendar sync')}</b><small>${L('Feste und Gedenktage in deinen eigenen Kalender holen', 'Bring feasts and memorial days into your own calendar')}</small></div><span class="chev">›</span></button>
      <button class="list-item" id="toVoice"><span class="set-ic" style="--c:#B8A8F0">✨</span><div class="grow"><b>${L('Bibel-KI & Stimme', 'Bible AI & voice')}</b><small>${L('Jesus-Knopf, Stimme, Lautstärke, Sprache, Mikrofon', 'Jesus button, voice, volume, language, microphone')}</small></div><span class="chev">›</span></button>
      <button class="list-item" id="toToene"><span class="set-ic" style="--c:#8CC8F0">🎧</span><div class="grow"><b>${L('Töne', 'Sounds')}</b><small>${L('Regen, Feuer, Meer, Aquarium, Nachtmodus', 'Rain, fire, sea, aquarium, night mode')}</small></div><span class="chev">›</span></button></div>
    <details class="card rank-fold" id="trFold" ${trFoldOpen ? 'open' : ''}><summary><span>📖 ${L('Bibel-Übersetzung', 'Bible translation')}</span><small>${S.trOn ? TR_ONLINE[S.trOn][0] || S.trOn : TRANSLATIONS[S.tr]}</small><i class="chev">›</i></summary><div style="padding:0 18px 8px">${Object.keys(TRANSLATIONS).map(k => [k, TRANSLATIONS[k] + ' · offline', !S.trOn && S.tr === k]).concat(Object.keys(TR_ONLINE).map(k => [k, TR_ONLINE[k][0] + ' · online', S.trOn === k])).map(x => `<button class="list-item" data-trs="${x[0]}" aria-pressed="${x[2]}"><div class="grow">${x[1]}</div><span class="gold">${x[2] ? '✓' : ''}</span></button>`).join('')}</div></details>`;
  const first = document.querySelectorAll('#main .page h2')[1] || document.querySelector('#main .page h2');
  if (first) first.before(box); else h1.after(box);
  const inh = [...document.querySelectorAll('#main .page .card')].find(c => c.querySelector('[data-tab="sprueche"]'));
  if (inh) { const pb = document.createElement('button'); pb.className = 'list-item'; pb.innerHTML = `<span class="gold">📜</span><div class="grow"><b>${L('Propheten-Quiz', 'Prophet quiz')}</b><small>${L('Jesus & die Propheten', 'Jesus & the prophets')}</small></div><span class="chev">›</span>`; pb.onclick = () => go('prophet'); inh.appendChild(pb); }
  $('#toDarst').onclick = () => { inDarst = true; PAGES.mehr(); $('#main').scrollTop = 0; };
  $('#toToene').onclick = () => go('toene');
  $('#toCalSync').onclick = () => calSubscribe();
  $('#trFold').ontoggle = e => { trFoldOpen = e.target.open; };
  document.querySelectorAll('[data-trs]').forEach(b => b.onclick = () => { const k = b.dataset.trs, y = $('#main').scrollTop; S.trOn = TR_ONLINE[k] ? k : ''; store.set('trOn', S.trOn); if (!S.trOn) { S.tr = k; store.set('tr', k); store.set('trManual', true); } PAGES.mehr().then(() => { $('#main').scrollTop = y; }); });
  $('#toVoice').onclick = () => { inVoice = true; PAGES.mehr(); $('#main').scrollTop = 0; };
};
// Tab „Mehr“ in der Navigation öffnet immer die Übersicht
document.addEventListener('click', e => { if (e.target.closest('#nav [data-tab="mehr"], #nav [data-t="mehr"]')) { inDarst = false; inVoice = false; } }, true);

// ---------- Start ----------
syncKiTab();
setTimeout(kiFab, 300);
if (DESK && DESK.onMode) DESK.onMode(() => setTimeout(kiFab, 50));
