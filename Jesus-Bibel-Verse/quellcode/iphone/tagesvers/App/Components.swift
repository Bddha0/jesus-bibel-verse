import SwiftUI
import UIKit

// MARK: - Tab-Leiste (schwebend, wie im Design)

struct FloatingTabBar: View {
    @Binding var tab: AppTab
    var again: () -> Void = {}
    @AppStorage("lang") private var lang = "de"
    @AppStorage("faith") private var faith = "christ"

    var body: some View {
        let t = L3(lang)
        HStack(spacing: 0) {
            if faith == "islam" {
                item(.heute, "moon.stars", t("Heute", "Today", "اليوم"))
                item(.koran, "book.closed", t("Koran", "Quran", "القرآن"))
                item(.gebet, "clock", t("Gebet", "Prayer", "الصلاة"))
                item(.weg, "point.topleft.down.to.point.bottomright.curvepath", t("Weg", "Path", "الطريق"))
                item(.mehr, "slider.horizontal.3", t("Mehr", "More", "المزيد"))
            } else {
                item(.heute, "sun.max", t("Heute", "Today", "اليوم"))
                item(.bibel, "book.closed", t("Bibel", "Bible", "الكتاب"))
                item(.kalender, "calendar", t("Kalender", "Calendar", "التقويم"))
                item(.beten, "heart", t("Beten", "Pray", "صلاة"))
                item(.wachsen, "leaf", t("Wachsen", "Grow", "النمو"))
                item(.tier, "camera.macro", t("Garten", "Garden", ""))
                item(.mehr, "slider.horizontal.3", t("Mehr", "More", "المزيد"))
            }
        }
        .padding(5)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.08)))
        .shadow(color: .black.opacity(0.3), radius: 18, y: 8)
    }

    private func item(_ value: AppTab, _ icon: String, _ label: String) -> some View {
        let on = tab == value || (value == .mehr && (tab == .ki || tab == .toene)) // Bibel-KI und Töne gehören zu „Mehr“
        return Button {
            if tab == value { again() }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { tab = value }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.app(size: 19, weight: .medium))
                Text(label).font(.app(size: 10, weight: on ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(on ? Theme.gold : Theme.muted)
            .background(on ? Theme.gold.opacity(0.14) : .clear, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - Bausteine

struct CardBackground: ViewModifier {
    var fill: Color = Theme.card
    var stroke: Color = Theme.line
    var radius: CGFloat = 24
    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if AppStyle.glass {
            // Glas ohne Live-Unschärfe: sieht auf dem weichen Hintergrund gleich aus, muss beim Scrollen aber nicht neu berechnet werden
            content
                .background(fill.opacity(0.74), in: shape)
                .overlay(shape.stroke(LinearGradient(colors: [Color.white.opacity(0.30), stroke.opacity(0.6), Color.white.opacity(0.08)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
        } else {
            content
                .background(fill, in: shape)
                .overlay(shape.stroke(stroke, lineWidth: 1))
        }
    }
}

extension View {
    func card(_ fill: Color = Theme.card, stroke: Color = Theme.line, radius: CGFloat = 24) -> some View {
        modifier(CardBackground(fill: fill, stroke: stroke, radius: radius))
    }

    /// Platz unten, damit die schwebende Tab-Leiste nichts verdeckt.
    func tabBarSpace() -> some View { modifier(TabBarSpace()) }
}

/// Platz unter dem Inhalt, damit Leiste und kleiner Player nie einen Knopf verdecken
private struct TabBarSpace: ViewModifier {
    @ObservedObject private var tones = TonePlayer.shared
    func body(content: Content) -> some View { content.padding(.bottom, tones.shown ? 180 : 110) }
}

struct Eyebrow: View {
    let text: String
    var color: Color = Theme.gold
    var body: some View {
        Text(text.uppercased())
            .font(.app(size: 11.5, weight: .semibold))
            .tracking(1.2)
            .foregroundStyle(color)
    }
}

/// Quiz: erst antippen, dann hiermit aufdecken
struct ConfirmButton: View {
    let action: () -> Void
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        Button(action: action) { Text(lang == "de" ? "Bestätigen" : "Confirm").frame(maxWidth: .infinity) }
            .buttonStyle(PrimaryButtonStyle())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(size: 15, weight: .semibold))
            .foregroundStyle(Theme.onGold)
            .padding(.horizontal, 20)
            .frame(minHeight: 46)
            .background(Theme.gold, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct RoundIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(size: 17, weight: .medium))
            .foregroundStyle(Theme.text)
            .frame(width: 46, height: 46)
            .background(Theme.card2, in: Circle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct Chip: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.app(size: 13.5, weight: selected ? .semibold : .medium))
                .padding(.horizontal, 16)
                .frame(minHeight: 38)
                .foregroundStyle(selected ? Theme.onGold : Theme.text)
                .background(selected ? Theme.gold : Theme.card, in: Capsule())
                .overlay(Capsule().stroke(selected ? Color.clear : Theme.line))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Bewegte Elemente (respektieren „Bewegung reduzieren“)

/// Weicher Lichtschein (steht still, damit das Scrollen flüssig bleibt).
struct GlowOrb: View {
    var color: Color = Theme.gold
    var size: CGFloat = 240

    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [color.opacity(0.32), color.opacity(0)], center: .center,
                                 startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
            .offset(x: -30, y: 20)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Pulsierender Punkt.
struct BreathingDot: View {
    var color: Color = Theme.gold
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var on = false
    var body: some View {
        Circle().fill(color).frame(width: 7, height: 7)
            .opacity(on ? 1 : 0.45)
            .onAppear {
                guard !reduce else { on = true; return }
                withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { on = true }
            }
            .accessibilityHidden(true)
    }
}

/// Kerze mit flackernder Flamme.
struct CandleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var flick = false
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: 0xF0C478).opacity(0.4), .clear], center: .center,
                                         startRadius: 0, endRadius: 36))
                    .frame(width: 72, height: 72)
                    .opacity(flick ? 1 : 0.6)
                Ellipse()
                    .fill(LinearGradient(colors: [Color(hex: 0xFFF1CF), Color(hex: 0xF0C478), Color(hex: 0xE39A4F)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 16, height: 27)
                    .scaleEffect(x: flick ? 0.93 : 1.04, y: flick ? 1.06 : 0.96, anchor: .bottom)
                    .rotationEffect(.degrees(flick ? 2 : -2), anchor: .bottom)
                    .offset(y: 18)
            }
            .frame(height: 50)
            Rectangle().fill(Color(hex: 0x3B3328)).frame(width: 2, height: 6)
            RoundedRectangle(cornerRadius: 5).fill(Color(hex: 0xEDE3D2)).frame(width: 30, height: 62)
        }
        .onAppear {
            guard !reduce else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { flick = true }
        }
        .accessibilityHidden(true)
    }
}

/// Kleine Pflanze, die sich sanft wiegt.
struct PlantView: View {
    var color: Color = Theme.sage
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var sway = false
    var body: some View {
        Image(systemName: "leaf.fill")
            .font(.app(size: 34))
            .foregroundStyle(color)
            .rotationEffect(.degrees(sway ? 4 : -4), anchor: .bottom)
            .onAppear {
                guard !reduce else { return }
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { sway = true }
            }
            .accessibilityHidden(true)
    }
}

/// Ring, der sich beim Erscheinen füllt.
struct ProgressRing: View {
    let progress: Double
    var color: Color = Theme.sage
    var track: Color = Theme.sage.opacity(0.2)
    var width: CGFloat = 8
    @State private var shown = 0.0
    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: width)
            Circle()
                .trim(from: 0, to: shown)
                .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .onAppear { withAnimation(.easeOut(duration: 1.4)) { shown = min(1, progress) } }
        .onChange(of: progress) { _, new in withAnimation(.easeOut(duration: 0.6)) { shown = min(1, new) } }
    }
}

/// Equalizer-Balken beim Vorlesen.
struct Equalizer: View {
    let active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduce
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.12, paused: !active || reduce)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(0..<4, id: \.self) { i in
                    Capsule()
                        .fill(Theme.gold)
                        .frame(width: 3, height: active && !reduce ? 6 + 14 * abs(sin(t * 3 + Double(i) * 0.9)) : 8)
                }
            }
            .frame(height: 20, alignment: .bottom)
        }
        .accessibilityHidden(true)
    }
}

/// Schonender Einblende-Effekt für Karten.
struct RiseIn: ViewModifier {
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown || reduce ? 1 : 0)
            .offset(y: shown || reduce ? 0 : 14)
            .onAppear {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.85).delay(delay)) { shown = true }
            }
    }
}

extension View {
    func riseIn(_ delay: Double = 0) -> some View { modifier(RiseIn(delay: delay)) }
}

/// Gemeinsames Datumsformat für gespeicherte Tage.
enum DayKey {
    static func of(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

/// Kleine Lichtpunkte, die langsam aufsteigen. Der Grafikchip zeichnet sie selbst – das Scrollen bleibt davon unberührt.
struct RisingLights: View {
    var color: Color = Theme.gold
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        if reduce {
            Color.clear
        } else {
            LightEmitter(color: UIColor(color)).accessibilityHidden(true)
        }
    }
}

private struct LightEmitter: UIViewRepresentable {
    let color: UIColor
    func makeUIView(context: Context) -> LightEmitterView { LightEmitterView(color: color) }
    func updateUIView(_ view: LightEmitterView, context: Context) {}
}

private final class LightEmitterView: UIView {
    private let emitter = CAEmitterLayer()

    init(color: UIColor) {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        let dot = UIGraphicsImageRenderer(size: CGSize(width: 12, height: 12)).image { c in
            color.setFill()
            c.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: 12, height: 12))
        }
        let cell = CAEmitterCell()
        cell.contents = dot.cgImage
        cell.birthRate = 1.6
        cell.lifetime = 9
        cell.velocity = 26
        cell.velocityRange = 10
        cell.emissionLongitude = -CGFloat.pi / 2
        cell.emissionRange = 0.25
        cell.scale = 0.12
        cell.scaleRange = 0.06
        cell.alphaSpeed = -0.1
        emitter.emitterShape = .line
        emitter.emitterCells = [cell]
        layer.addSublayer(emitter)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        emitter.frame = bounds
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.maxY)
        emitter.emitterSize = CGSize(width: bounds.width, height: 1)
    }
}
