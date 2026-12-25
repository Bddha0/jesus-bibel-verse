import SwiftUI

/// „So funktioniert alles“ – kurze Erklärungen in den Einstellungen
struct GuideView: View {
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("So funktioniert alles", "How everything works")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Kurz erklärt: was die App kann und wofür es Senfkörner gibt.", "In short: what the app can do and what gives you seeds.")).font(.app(size: 14)).foregroundStyle(Theme.muted)
                row("🌱", t("Senfkörner & Ränge", "Mustard seeds & ranks"), t("Mit Senfkörnern steigst du durch 40 Ränge auf, vom Suchenden bis zum Propheten. Am Tag sind bis zu 2.500 möglich. Den letzten Rang gibt es nach einem Abschlusstest. „Insgesamt“ bestimmt deinen Rang, „zum Einlösen“ kannst du für Belohnungen ausgeben.", "Mustard seeds take you through 40 ranks, from Seeker to Prophet. Up to 2,500 count per day. The last rank comes after a final test. The total decides your rank, the seeds “to spend” can be used for rewards."))
                row("✅", t("Aufgaben", "Tasks"), t("Drei am Tag, zusammen 200 Senfkörner. Erledigte Aufgaben kannst du bis zum nächsten Tag so oft ansehen, wie du willst. Punkte gibt es dafür nur einmal.", "Three a day, 200 seeds in total. You can look at finished tasks as often as you like until the next day. Seeds are given only once."))
                row("📖", t("In der Bibel lesen", "Reading the Bible"), t("Jedes Kapitel bringt einmal am Tag 10 Senfkörner. Wer länger liest und dabei weiterblättert, bekommt alle 5 Minuten still 3 dazu. Das zählt bis zu 5 Stunden am Stück und höchstens 8 Stunden am Tag.", "Every chapter gives 10 seeds once a day. If you keep reading and turning pages, you quietly get 3 more every 5 minutes. This counts for up to 5 hours in a row and 8 hours a day."))
                row("🙏", t("Gebete", "Prayers"), t("5 Senfkörner je Gebet, bis zu 10 Gebete am Tag. Weiterbeten kannst du immer.", "5 seeds per prayer, up to 10 prayers a day. You can always keep praying."))
                row("❓", t("Quiz & Spiele", "Quizzes & games"), t("Richtige Antworten bringen Senfkörner, falsche kosten ein paar. Gewonnene Spiele bringen 1 bis 2, höchstens 10 am Tag, der Garten bis zu 30. Dein Rang geht nie verloren.", "Right answers give seeds, wrong ones cost a few. Games give 1 to 2 per win, up to 10 a day, the garden up to 30. You never lose your rank."))
                row("🪴", t("Senfkorn-Garten", "Mustard Seed Garden"), t("Säe Pflanzen aus der Bibel, gieße sie und stell das Licht ein: Zieh die Lampe so weit herunter, bis der Ring grün wird, und zieh sie höher, wenn die Pflanze wächst. Bleibt das Licht fast immer richtig, erntest du mehr. Ab und zu wächst eine goldene Pflanze, die doppelt trägt. Bis zu 6 Töpfe stehen nebeneinander: Wische nach links oder tippe auf den Pfeil, um die nächsten zwei zu sehen. An der Tür klopfen Leute aus der Bibel. Sie fragen nach dem, was du im Lager hast. Verschenkst du deine Ernte, bekommst du viele Herzen, schaltest neue Pflanzen frei und erhältst ein paar Münzen als Dankeschön. Verkaufst du sie, bekommst du Münzen, nie für echtes Geld. Über das Zahnrad unter jedem Topf wählst du Licht, Topf, Dünger und Klima. Jede Pflanze hat eine Lieblingstemperatur: Lampen wärmen verschieden stark, dazu gibt es Heizmatte und Lüfter. Im Laden findest du außerdem Räume, Tapeten, Fenster und Deko, auch für Weihnachten und Ostern. Bewässerung, Lampenlift, Klima-Automatik und Erntekorb nehmen dir Arbeit ab. Die Komplettanlage macht das alles in einem und wächst Stufe für Stufe. Ihr Wasser füllst du unten über 💧 nach. Beim Säen tippst du jedes Mal eine Sorte an und bestätigst sie. Gute und edle Samen brauchen länger, bringen aber viel mehr, und Dünger lässt die Pflanze bis zur Ernte schneller wachsen und gießt sie gleich mit. Im Laden siehst du vorher, wie viel Zeit er spart. Jeden Tag gibt es drei Tagesaufgaben, zu finden über 📋 oben im Garten. Dafür bekommst du Münzen, und wenn du alle drei schaffst, dazu Herzen und einen Bibelvers. Die Pflanzen wachsen auch weiter, wenn die App zu ist, und sterben nie. Ohne Wasser machen sie nur Pause. Jede Ernte bringt 1 Senfkorn, bis zu 30 am Tag.", "Sow plants from the Bible, water them and set the light: drag the lamp down until the ring turns green, and raise it as the plant grows. If the light stays right most of the time, you harvest more. Now and then a golden plant grows that yields double. Up to 6 pots stand side by side: swipe left or tap the arrow to see the next two. People from the Bible knock at the door. They ask for what you have in stock. Give your harvest away to earn many hearts, unlock new plants and get a few coins as a thank-you. Sell it to earn coins, never real money. The gear below each pot lets you choose light, pot, feed and climate. Every plant has a favourite temperature: lamps give off different heat, and there are a heat mat and a fan. The shop also has rooms, wallpaper, windows and decorations, including Christmas and Easter. Watering, lamp lift, automatic climate and harvest basket do the work for you. The complete system does it all in one and grows level by level. Refill its water with 💧 at the bottom. Each time you sow, tap a plant and confirm it. Good and finest seeds take longer but give much more, and fertiliser makes the plant grow faster until harvest. Every day brings three daily tasks, found under 📋 at the top of the garden. They earn coins, and finishing all three also earns hearts and a Bible verse. Plants keep growing while the app is closed and never die. Without water they only pause. Every harvest gives 1 mustard seed, up to 30 a day."))
                row("🔥", t("Flamme", "Flame"), t("Sie zählt die Tage hintereinander, an denen du etwas gemacht hast. Ein Tag Pause setzt sie zurück.", "It counts the days in a row on which you did something. One missed day resets it."))
                row("🎧", t("Töne", "Sounds"), t("Tippe auf das große Bild für den ganzen Bildschirm. Der Mond öffnet den Nachtmodus: Handy quer neben das Bett legen, dunkle Uhr, kurz antippen macht hell. Der Ton läuft auch bei ausgeschaltetem Bildschirm weiter.", "Tap the big picture for full screen. The moon opens night mode: put the phone sideways next to your bed, dim clock, a tap brightens it. The sound keeps playing with the screen off."))
                row("🧩", "Widgets", t("Die Widgets bekommen Rang, Aufgaben und Kerzen aus der App. Ob die Verbindung steht, siehst du unter Mehr → Widgets.", "The widgets get rank, tasks and candles from the app. You can check the connection under More → Widgets."))
                row("🔒", t("Deine Daten", "Your data"), t("Fortschritt, Gebete und Notizen bleiben auf deinem Gerät. Nur Fragen an die Bibel-KI und das Wetter brauchen das Internet.", "Progress, prayers and notes stay on your device. Only questions to the Bible AI and the weather need the internet."))
            }
            .padding(.horizontal, 20).padding(.top, 8)
            .tabBarSpace()
        }
        .background(AppBackground())
    }
    private func row(_ icon: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(icon).font(.system(size: 24))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                Text(text).font(.app(size: 14)).foregroundStyle(Theme.muted).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16).card(radius: 18)
    }
}

struct MenuRow: View {
    let icon: String, title: String, sub: String
    var body: some View {
        HStack(spacing: 12) {
            Text(icon).font(.system(size: 20)).frame(width: 40, height: 40).background(Theme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted).multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13)).foregroundStyle(Theme.muted)
        }
        .padding(12).card(radius: 18)
    }
}

/// Alle Inhalte der App auf einer Seite
struct ContentsView: View {
    @AppStorage("lang") private var lang = "de"
    @EnvironmentObject private var state: AppState
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(t("Inhalte", "Contents")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text).padding(.bottom, 4)
                head(t("Quiz", "Quizzes"))
                link("❓", t("Quiz des Tages", "Daily quiz"), t("Jeden Tag 5 neue Fragen", "5 new questions every day")) { DailyQuizView() }
                link("📜", t("Propheten-Quiz", "Prophet quiz"), t("Über 460 Fragen", "More than 460 questions")) { ProphetQuizView() }
                link("🔥", t("Bibel-Quiz", "Bible quiz"), t("Drei Schwierigkeiten", "Three levels")) { BigQuizView() }
                head(t("Spiele", "Games"))
                jump("🪴", t("Senfkorn-Garten", "Mustard Seed Garden"), t("Säen, Licht einstellen, ernten und verschenken", "Sow, set the light, harvest and give"), .tier)
                link("🎮", t("Alle Spiele", "All games"), t("Puzzle, Memory, Wortsuche, Lückentext und mehr", "Puzzle, memory, word search, fill the gap and more")) { GamesView() }
                link("🔎", t("Bibel-Wortsuche", "Bible word search"), t("Finde 6 biblische Wörter", "Find 6 Bible words")) { WordSearchView() }
                head(t("Hören & Ruhe", "Listen & rest"))
                jump("🎧", t("Töne", "Sounds"), t("Regen, Feuer, Meer, Aquarium, Nachtmodus", "Rain, fire, sea, aquarium, night mode"), .toene)
                link("🍃", t("Stille Zeit", "Quiet time"), t("Ein paar Minuten nur mit Gott", "A few minutes alone with God")) { SilenceView() }
                head(t("Bibel & Gebet", "Bible & prayer"))
                jump("📖", t("Bibel", "Bible"), t("9 Übersetzungen, Suche, Vorlesen", "9 translations, search, read aloud"), .bibel)
                jump("🙏", t("Gebete", "Prayers"), t("Für morgens, abends und jede Lage", "For morning, evening and every situation"), .beten)
                link("🗓", t("Leseplan", "Reading plan"), t("Jeden Tag ein paar Kapitel", "A few chapters every day")) { ReadingPlanView() }
                link("💌", t("Gebetstagebuch", "Prayer journal"), t("Anliegen aufschreiben, Erhörtes festhalten", "Write down requests, keep what was answered")) { PrayerJournalView() }
                jump("⛪", t("Kalender", "Calendar"), t("Feste, Gedenktage, Geschichte", "Feasts, memorials, history"), .kalender)
                link("❝", t("Sprüche", "Quotes"), t("Über 500 mit Quelle", "More than 500 with source")) { SayingsView() }
                head(t("Bilder & Widgets", "Pictures & widgets"))
                link("🖼", "Wallpaper", t("Gemälde und Farben mit Vers", "Paintings and colors with a verse")) { WallpaperView() }
                link("🎨", t("Wallpaper-Studio", "Wallpaper studio"), t("Eigene Bilder gestalten", "Design your own pictures")) { StudioView() }
                link("🧩", "Widgets", t("13 Widgets für Home- und Sperrbildschirm", "13 widgets for home and lock screen")) { WidgetInfoView() }
                head(t("Dein Weg", "Your path"))
                link("⛰", t("Alle 40 Stufen", "All 40 ranks"), t("Vom Suchenden bis zum Propheten", "From Seeker to Prophet")) { RanksView() }
                link("🎁", t("Belohnungen", "Rewards"), t("App-Icons, Abzeichen, Kerzen", "App icons, badges, candles")) { RewardsView() }
                link("📊", t("Statistik", "Statistics"), t("Was du schon geschafft hast", "What you have done so far")) { StatsView() }
            }
            .padding(.horizontal, 20).padding(.top, 8)
            .tabBarSpace()
        }
        .background(AppBackground())
    }
    private func head(_ s: String) -> some View { Text(s).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.muted).padding(.top, 10) }
    private func link<D: View>(_ i: String, _ a: String, _ b: String, @ViewBuilder _ d: @escaping () -> D) -> some View { NavigationLink { d() } label: { MenuRow(icon: i, title: a, sub: b) }.buttonStyle(.plain) }
    private func jump(_ i: String, _ a: String, _ b: String, _ tab: AppTab) -> some View { Button { state.tab = tab } label: { MenuRow(icon: i, title: a, sub: b) }.buttonStyle(.plain) }
}
