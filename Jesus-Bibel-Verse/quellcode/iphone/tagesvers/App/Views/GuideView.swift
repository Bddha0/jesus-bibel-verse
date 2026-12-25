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
                row("❓", t("Quiz & Spiele", "Quizzes & games"), t("Richtige Antworten bringen Senfkörner, falsche kosten ein paar. Gewonnene Spiele bringen 1 bis 2, höchstens 10 am Tag. Dein Rang geht nie verloren.", "Right answers give seeds, wrong ones cost a few. Games give 1 to 2 per win, up to 10 a day. You never lose your rank."))
                row("🐑", t("Arche-Freunde", "Ark Friends"), t("Such dir einen von 50 Freunden aus: Tiere, Fantasiefiguren und Bibelhelden. Sie wohnen in fünf Zimmern, unten in der Leiste oder per Wischen wechselst du. In der Küche ziehst du das Futter zum Mund, im Bad erst Seife, dann Dusche, im Schlafzimmer machst du das Licht aus. Der Hut-Knopf öffnet den Kleiderschrank mit Hüten, Frisuren, Brillen, Schmuck, Uhren, Tattoos, Kleidung, Deko und Tapeten. Anprobieren ist gratis, gekauft wird mit Groschen, die du beim Pflegen und Spielen verdienst, nie mit echtem Geld. Pflege lässt deinen Freund wachsen: groß ist es frühestens nach gut drei Wochen, und eure Freundschaft wächst danach weiter bis Stufe 50. Es stirbt nie: Vergisst du es einmal, wird es nur traurig und hungrig. Im Wolkenflug, im Hüpflauf und beim Manna-Fangen jagt ihr eurem Rekord nach. Auf Spaziergängen findet ihr Bibelverse und geht den Jesus-Weg: 24 Stationen aus dem Leben Jesu mit je einer Frage. Im Garten säst du Korn, Karotten und Senf als Futter. Senfkörner gibt es für Spaziergänge, richtige Antworten, geernteten Senf und wenn dein Tier wächst.", "Choose one of 50 friends: animals, fantasy figures and Bible heroes. They live in five rooms; switch with the bar below or by swiping. In the kitchen you drag food to the mouth, in the bathroom use soap first, then the shower, and in the bedroom you turn off the light. The hat button opens the wardrobe with hats, hairstyles, glasses, jewellery, watches, tattoos, clothes, decor and wallpaper. Trying on is free; you buy with coins earned by caring and playing, never with real money. Care makes your friend grow: it is fully grown after three weeks at the earliest, and your friendship keeps growing up to level 50. It never dies: if you forget it for a while, it only gets sad and hungry. Chase your best score in Cloud flight, Jump & run and Catch the manna. On walks you find Bible verses and follow the way of Jesus: 24 stations from his life with one question each. In the garden you sow grain, carrots and mustard as food. You earn mustard seeds for walks, correct answers, harvested mustard and when your pet grows."))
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
                jump("🐑", t("Arche-Freunde", "Ark Friends"), t("Tier pflegen und Jesus kennenlernen", "Care for your pet and get to know Jesus"), .tier)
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
