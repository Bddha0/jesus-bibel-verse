import SwiftUI
import UIKit
import AVFoundation

/// Kurze Videos zu den Tönen: 20 Sekunden, nahtlose Schleife, ohne eigenen Ton
enum ToneVideo {
    static func file(_ n: String?, _ ext: String) -> URL? { n.flatMap { Bundle.main.url(forResource: "video_" + $0, withExtension: ext) } }
    static func image(_ n: String?) -> UIImage? { file(n, "jpg").flatMap { UIImage(contentsOfFile: $0.path) } }
    static func poster(_ t: Tone) -> UIImage? { image(t.v) }
}

/// Video, wenn vorhanden – sonst das gezeichnete Bild. Im großen Player ist hochkant und quer immer das ganze Bild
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
/// Kleines Bild für die Kacheln
struct ToneThumb: View {
    let tone: Tone
    var body: some View {
        if let p = ToneVideo.poster(tone) { Color.clear.overlay(Image(uiImage: p).resizable().scaledToFill()).clipped().accessibilityHidden(true) }
        else { ToneScene(tone: tone) }
    }
}

struct LoopVideo: UIViewRepresentable {
    let url: URL
    let playing: Bool
    func makeUIView(context: Context) -> LoopVideoView { LoopVideoView(frame: .zero) }
    func updateUIView(_ v: LoopVideoView, context: Context) { v.show(url, playing) }
    static func dismantleUIView(_ v: LoopVideoView, coordinator: ()) { v.stop() }
}
final class LoopVideoView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    private let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?
    private var current: URL?
    private var wants = false
    private var token: NSObjectProtocol?

    override init(frame: CGRect) {
        super.init(frame: frame)
        player.isMuted = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        (layer as? AVPlayerLayer)?.player = player
        (layer as? AVPlayerLayer)?.videoGravity = .resizeAspectFill
        isUserInteractionEnabled = false
        token = NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            if let s = self, s.wants { s.player.play() }
        }
    }
    required init?(coder: NSCoder) { nil }
    deinit { if let token { NotificationCenter.default.removeObserver(token) } }

    func show(_ url: URL, _ playing: Bool) {
        if url != current {
            current = url
            looper?.disableLooping(); player.removeAllItems()
            looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        }
        wants = playing
        if playing { player.play() } else { player.pause() }
    }
    func stop() { wants = false; player.pause(); looper?.disableLooping(); player.removeAllItems() }
}

// MARK: - Nachtmodus: dunkle Uhr fürs iPhone neben dem Bett

/// Querformat ist nur im großen Player, im Nachtmodus und im Garten erlaubt
final class Turn: NSObject, UIApplicationDelegate {
    static var allowed: UIInterfaceOrientationMask = .portrait
    /// Gilt wieder, wenn der große Player zugeht: im Garten auch quer, sonst hochkant
    static var base: UIInterfaceOrientationMask = .portrait
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { Turn.allowed }
    static func set(_ m: UIInterfaceOrientationMask, force: Bool = false) {
        allowed = m
        guard let s = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        var top = s.windows.first { $0.isKeyWindow }?.rootViewController
        while let n = top { n.setNeedsUpdateOfSupportedInterfaceOrientations(); top = n.presentedViewController }
        if force { s.requestGeometryUpdate(.iOS(interfaceOrientations: m)) { _ in } }
    }
}

struct NightClock: View {
    let close: () -> Void
    @AppStorage("lang") private var lang = "de"
    @AppStorage("wecker.on") private var alarmOn = false
    @AppStorage("wecker.min") private var alarmMin = 420
    @ObservedObject private var p = TonePlayer.shared
    @State private var bright = true
    @State private var touch = 0
    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ZStack {
            Color.black.ignoresSafeArea()
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let m = (ctx.date.timeIntervalSinceReferenceDate / 60).rounded(.down), loc = Locale(identifier: en ? "en_US" : "de_DE")
                GeometryReader { g in
                    VStack(spacing: 6) {
                        Text(ctx.date, format: Date.FormatStyle(locale: loc).hour().minute())
                            .font(.system(size: min(g.size.width * 0.3, g.size.height * 0.5), weight: .thin, design: .rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                            .opacity(bright ? 0.9 : 0.28)
                        Text(ctx.date, format: Date.FormatStyle(locale: loc).weekday(.wide).day().month(.wide)).font(.system(size: 17)).opacity(bright ? 0.75 : 0.2)
                        HStack(spacing: 14) {
                            if p.playing, let s = ToneStore.find(p.current) { Text("♪ " + s.name(en)) }
                            if alarmOn { Text(String(format: "⏰ %02d:%02d", alarmMin / 60, alarmMin % 60)) }
                        }
                        .font(.system(size: 15)).opacity(bright ? 0.75 : 0.2)
                        if bright {
                            HStack(spacing: 22) {
                                Button { p.toggle(); wake() } label: { Image(systemName: p.playing ? "pause.fill" : "play.fill").font(.system(size: 24, weight: .bold)).frame(width: 58, height: 58).background(Color.white.opacity(0.1), in: Circle()) }
                                    .accessibilityLabel(p.playing ? "Pause" : t("Abspielen", "Play"))
                                Menu { SleepMenu() } label: { Image(systemName: "moon.zzz").font(.system(size: 21)).frame(width: 58, height: 58).background(Color.white.opacity(0.1), in: Circle()) }
                                    .accessibilityLabel("Timer")
                                Button(t("Beenden", "Close")) { close() }.font(.system(size: 17, weight: .semibold)).padding(.horizontal, 22).frame(height: 58).background(Color.white.opacity(0.1), in: Capsule())
                            }
                            .padding(.top, 8).transition(.opacity)
                        }
                    }
                    .foregroundStyle(Color(red: 1, green: 0.6, blue: 0.36))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    // wandert langsam, damit sich nichts einbrennt
                    .offset(x: sin(m * 0.9) * 14, y: cos(m * 0.7) * 10)
                    .animation(.easeInOut(duration: 3), value: m)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { wake() }
        .statusBarHidden().persistentSystemOverlays(.hidden)
        .task(id: touch) { try? await Task.sleep(for: .seconds(6)); if !Task.isCancelled { withAnimation(.easeInOut(duration: 1.2)) { bright = false } } }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true; Turn.set(.landscape, force: true) }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false; Turn.set(.allButUpsideDown) }
    }
    private func wake() { withAnimation(.easeOut(duration: 0.3)) { bright = true }; touch += 1 }
}
