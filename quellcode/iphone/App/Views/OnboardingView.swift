import SwiftUI

/// Erster Start: Sprache wählen.
struct OnboardingView: View {
    let onDone: () -> Void
    @AppStorage("lang") private var lang = "de"
    @AppStorage("faith") private var faith = "christ"

    var body: some View {
        let t = L3(lang)
        ZStack {
            Color.black.ignoresSafeArea()
            GeometricPattern(color: Color(hex: 0xD4AF37).opacity(0.07), spacing: 46).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 6) {
                        Text("Jesus").font(.app(size: 54, weight: .heavy, design: .serif)).foregroundStyle(Color(hex: 0xD4AF37))
                        Text("Bibel & Verse").font(.app(size: 20, weight: .medium, design: .serif)).foregroundStyle(.white)
                    }
                    .padding(.top, 50)

                    HStack(spacing: 6) {
                        ForEach(AppLang.options.indices, id: \.self) { i in
                            let opt = AppLang.options[i]
                            let on = lang == opt.0
                            Button { withAnimation(.snappy) { lang = opt.0 } } label: {
                                Text(opt.1).font(.app(size: 14, weight: on ? .bold : .medium))
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .foregroundStyle(on ? .black : .white)
                                    .background(on ? Color(hex: 0xD4AF37) : Color.white.opacity(0.08), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text(t("Tagesvers, Bibel, echte Gebete, Kalender und „Näher zu Jesus finden“.", "Daily verse, Bible, real prayers, calendar and \"Closer to Jesus\".", ""))
                        .font(.app(size: 16)).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)

                    Button { faith = "christ"; onDone() } label: {
                        Text(t("Los geht's", "Let's go", "لنبدأ")).font(.app(size: 17, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .foregroundStyle(.black)
                            .background(Color(hex: 0xD4AF37), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 24)
            }
        }
        .environment(\.layoutDirection, AppLang.direction(lang))
        .preferredColorScheme(.dark)
    }

    private func choice(_ f: FaithMode, _ title: String, _ sub: String) -> some View {
        let on = faith == f.rawValue
        return Button { withAnimation(.snappy) { faith = f.rawValue } } label: {
            HStack(spacing: 16) {
                Image(systemName: f.symbol).font(.app(size: 26)).foregroundStyle(Color(hex: 0xD4AF37))
                    .frame(width: 54, height: 54)
                    .background(Color(hex: 0xD4AF37).opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.app(size: 18, weight: .bold)).foregroundStyle(.white)
                    Text(sub).font(.app(size: 13)).foregroundStyle(.white.opacity(0.65)).multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.app(size: 24))
                    .foregroundStyle(on ? Color(hex: 0xD4AF37) : .white.opacity(0.3))
            }
            .padding(16)
            .background(Color.white.opacity(on ? 0.1 : 0.04), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(on ? Color(hex: 0xD4AF37) : Color.white.opacity(0.1), lineWidth: on ? 2 : 1))
        }
        .buttonStyle(.plain)
    }
}
