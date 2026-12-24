# Nachtrag zu 3.5: im großen Ton-Player nur das Video zeigen (tippen, nach 10 Sekunden von selbst), nichts abgeschnitten.
# Läuft beim Bauen direkt nach dem Entpacken. Neuere Pakete, die das schon enthalten, bleiben unverändert.
# Aufruf: python3 nachtrag.py ORDNER [videos]
import glob, json, os, shutil, sys, zipfile
R = sys.argv[1] if len(sys.argv) > 1 else '.'
P = lambda *x: os.path.join(R, *x)

def tausche(datei, paare):
    s = open(P(datei), encoding='utf-8').read()
    for alt, neu in paare:
        assert alt in s, 'Stelle nicht gefunden in ' + datei + ': ' + alt[:60]
        s = s.replace(alt, neu, 1)
    open(P(datei), 'w', encoding='utf-8').write(s)
    print('Nachtrag eingebaut:', datei)

def toene(datei):
    # Hochkant dieselbe Szene; echte Aufnahmen zeigen das ganze Bild mit unscharfem Rand
    eigen = {'huette_schnee', 'huette_regen', 'fenster', 'dach', 'auto', 'wagen', 'zelt', 'berg', 'see', 'strand', 'mond', 'zug', 'nacht'}
    d = json.load(open(P(datei), encoding='utf-8'))
    for s in d['sounds']:
        if s.get('h') and s.get('v') not in eigen: s.pop('h')
    json.dump(d, open(P(datei), 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))

W = 'plattform/web/'
if os.path.exists(P(W, 'v35.js')) and 'cleanT' not in open(P(W, 'v35.js'), encoding='utf-8').read():
    toene(W + 'data/sounds.json')
    tausche(W + 'v35.js', [
        ("fit = tall && n === s.v;", "va = n === s.h && n !== s.v ? 9 / 16 : 16 / 9, ba = box.clientWidth / Math.max(1, box.clientHeight), fit = box.id === 'tnFull' && Math.abs(ba / va - 1) > .04;"),
        ("v.classList.toggle('fit', fit);", "v.classList.toggle('fit', fit); v.classList.toggle('wide', fit && ba > va); v.classList.toggle('low', fit && ba < va && va > 1); v.style.aspectRatio = fit ? String(va) : '';"),
        ("const _openTP = openTonePlayer;", """// Nur das Video: einmal tippen blendet alles aus, noch einmal tippen holt es zurück, nach 10 Sekunden von selbst
let cleanT; function cleanLater() { clearTimeout(cleanT); cleanT = setTimeout(() => { const d = $('#tnFull'); if (!d) return; if (!TN.on || $('#night') || ($('#sheet') && !$('#sheet').hidden) || d.contains(document.activeElement) && document.activeElement.matches(':focus-visible') && document.activeElement.matches('button')) return cleanLater(); d.classList.add('clean'); }, window.TEST_CLEAN || 10000); }
function cleanInit(d) { let x0 = 0, y0 = 0; d.addEventListener('pointerdown', e => { x0 = e.clientX; y0 = e.clientY; cleanLater(); }); d.addEventListener('input', cleanLater);
  d.addEventListener('click', e => { if (Math.hypot(e.clientX - x0, e.clientY - y0) > 12) return; if (d.classList.contains('clean')) d.classList.remove('clean'); else if (!e.target.closest('button, input, label')) d.classList.add('clean'); cleanLater(); }); cleanLater(); }
document.addEventListener('keydown', () => { const d = $('#tnFull'); if (d) { d.classList.remove('clean'); cleanLater(); } });
const _openTP = openTonePlayer;"""),
        ("openTonePlayer = function () { _openTP(); const t", "openTonePlayer = function () { _openTP(); const D = $('#tnFull'); if (D && !D.dataset.c) { D.dataset.c = 1; cleanInit(D); } const t"),
    ])
    c = open(P(W, 'style.css'), encoding='utf-8').read()
    i = c.index('.tn-vid.fit {'); j = c.index(chr(10), i)
    c = c[:i] + """.tn-vid.fit { inset: auto; left: 0; top: 50%; width: 100%; height: auto; transform: translateY(-50%); transition: top .5s ease; -webkit-mask: linear-gradient(transparent, #000 7%, #000 93%, transparent); mask: linear-gradient(transparent, #000 7%, #000 93%, transparent); } .tn-vid.fit.low { top: 31%; } .clean .tn-vid.fit.low { top: 50%; }
.tn-vid.fit.wide { top: 0; left: 50%; width: auto; height: 100%; transform: translateX(-50%); -webkit-mask: linear-gradient(90deg, transparent, #000 5%, #000 95%, transparent); mask: linear-gradient(90deg, transparent, #000 5%, #000 95%, transparent); }
#tnFull .f-top, #tnFull .f-in, #tnFull .tn-shade, #tnFull .tn-bars { transition: opacity .45s; } #tnFull.clean { cursor: none; } #titlebar { transition: opacity .45s; } html:has(#tnFull.clean) #titlebar { opacity: 0; pointer-events: none; } #tnFull.clean .f-top, #tnFull.clean .f-in, #tnFull.clean .tn-shade, #tnFull.clean .tn-bars { opacity: 0; pointer-events: none; }""" + c[j:]
    open(P(W, 'style.css'), 'w', encoding='utf-8').write(c)

A = 'tagesvers/App/'
if os.path.exists(P(A, 'Views/ToneVideo.swift')) and 'var clean' not in open(P(A, 'Views/ToneVideo.swift'), encoding='utf-8').read():
    toene(A + 'Resources/sounds.json')
    tausche('tagesvers/project.yml', [('CURRENT_PROJECT_VERSION: "32"', 'CURRENT_PROJECT_VERSION: "33"')])
    s = open(P(A, 'Views/ToneVideo.swift'), encoding='utf-8').read()
    i = s.index('/// Video, wenn vorhanden'); j = s.index('/// Kleines Bild für die Kacheln')
    s = s[:i] + '''/// Video, wenn vorhanden – sonst das gezeichnete Bild. Im großen Player ist hochkant und quer immer das ganze Bild
/// zu sehen; was übrig bleibt, füllt derselbe Ausschnitt unscharf.
struct ToneStage: View {
    let tone: Tone
    let playing: Bool
    var time: Double = 3.7
    var full = false
    /// Nur das Video: dann sitzt es genau in der Mitte
    var clean = false
    var body: some View {
        GeometryReader { g in
            let W = g.size.width, H = max(1, g.size.height), tall = H > W * 1.2
            let own = tall && ToneVideo.file(tone.h, "mp4") != nil, name = own ? tone.h : tone.v
            if let u = ToneVideo.file(name, "mp4") {
                let img = ToneVideo.image(name), va: CGFloat = own ? 9 / 16 : 16 / 9, fit = full && abs(W / H / va - 1) > 0.04
                let w = fit ? min(W, H * va) : W, h = fit ? w / va : H, side = w < W
                ZStack {
                    if let img { Image(uiImage: img).resizable().scaledToFill().frame(width: W, height: H).blur(radius: fit ? 28 : 0, opaque: true).overlay(Color.black.opacity(fit ? 0.35 : 0)).clipped() }
                    LoopVideo(url: u, playing: playing).frame(width: w, height: h)
                        .mask {
                            LinearGradient(stops: fit ? [.init(color: .clear, location: 0), .init(color: .black, location: 0.06), .init(color: .black, location: 0.94), .init(color: .clear, location: 1)] : [.init(color: .black, location: 0), .init(color: .black, location: 1)],
                                           startPoint: side ? .leading : .top, endPoint: side ? .trailing : .bottom)
                        }
                        .offset(y: fit && !side && !own && !clean ? -H * 0.19 : 0)
                }
                .frame(width: W, height: H)
            } else { ToneScene(tone: tone, time: time) }
        }
        .accessibilityHidden(true)
    }
}

''' + s[j:]
    open(P(A, 'Views/ToneVideo.swift'), 'w', encoding='utf-8').write(s)
    tausche(A + 'Views/TonesView.swift', [
        ('    @State private var night = false', '''    @State private var night = false
    /// Nur das Video: einmal tippen blendet alles aus, noch einmal tippen holt es zurück, nach 10 Sekunden von selbst
    @State private var clean = false
    @State private var ping = 0'''),
        ('&& !night, time: time)', '&& !night, time: time, full: true, clean: clean)'),
        ('if p.playing { ToneBars(level: p.level, time: time).frame(height: 130)', 'if p.playing && !clean { ToneBars(level: p.level, time: time).frame(height: 130)'),
        ('''                .ignoresSafeArea()
                LinearGradient(''', '''                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.easeInOut(duration: 0.45)) { clean.toggle() }; ping += 1 }
                LinearGradient('''),
        ('endPoint: .bottom).ignoresSafeArea().allowsHitTesting(false)', 'endPoint: .bottom).ignoresSafeArea().allowsHitTesting(false).opacity(clean ? 0 : 1)'),
        ('.padding(.top, 8).padding(.bottom, 22)', '''.padding(.top, 8).padding(.bottom, 22)
                .opacity(clean ? 0 : 1).allowsHitTesting(!clean)'''),
        ('        .overlay { if night {', '''        .statusBarHidden(clean).persistentSystemOverlays(clean ? .hidden : .automatic)
        .onChange(of: p.volume) { _, _ in ping += 1 }
        .onChange(of: p.playing) { _, _ in ping += 1 }
        .onChange(of: p.current) { _, _ in ping += 1 }
        .onChange(of: showMix || showAlarm || night) { _, _ in ping += 1 }
        .task(id: ping) {
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, p.playing, !showMix, !showAlarm, !night, !UIAccessibility.isVoiceOverRunning else { return }
            withAnimation(.easeInOut(duration: 0.6)) { clean = true }
        }
        .overlay { if night {'''),
    ])

if 'videos' in sys.argv:
    # Videos zu den Tönen und die großen Bibeltexte dazulegen (liegen nur einmal auf GitHub)
    os.makedirs('/tmp/vid', exist_ok=True)
    for z in sorted(glob.glob('**/Videos*.zip', recursive=True)):
        with zipfile.ZipFile(z) as f:
            for n in f.namelist():
                if n.endswith(('.mp4', '.jpg')): open('/tmp/vid/' + os.path.basename(n), 'wb').write(f.read(n))
    for x in glob.glob('Jesus-Bibel-Verse/videos/*.mp4') + glob.glob('Jesus-Bibel-Verse/videos/*.jpg'): shutil.copy(x, '/tmp/vid/')
    ios, web = P('tagesvers/App/Resources'), P('plattform/web/data')
    for x in glob.glob('/tmp/vid/*'):
        if os.path.isdir(ios): shutil.copy(x, ios + '/video_' + os.path.basename(x))
        if os.path.isdir(web): os.makedirs(web + '/videos', exist_ok=True); shutil.copy(x, web + '/videos/')
    if os.path.isdir(ios):
        for z in sorted(glob.glob('**/Mac v*.zip', recursive=True)):
            with zipfile.ZipFile(z) as f:
                for n in f.namelist():
                    b = os.path.basename(n)
                    if '/web/data/bible_' in n and b.endswith('.json') and not os.path.exists(ios + '/' + b): open(ios + '/' + b, 'wb').write(f.read(n))
    print('Videos:', len(glob.glob('/tmp/vid/*.mp4')))
